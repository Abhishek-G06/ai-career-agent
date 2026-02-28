-- =============================================================================
-- 011_indexes.sql
-- All non-vector indexes: B-tree, GIN, composite, partial
-- 27 indexes total as specified in ERD §7
-- =============================================================================

-- ---------------------------------------------------------------------------
-- users
-- ---------------------------------------------------------------------------

-- Login lookup path. Lowercase normalization enforced at application layer.
-- CREATE UNIQUE INDEX users_email_uidx
--     ON users (email);

-- ---------------------------------------------------------------------------
-- profiles
-- ---------------------------------------------------------------------------

-- 1:1 lookup path from user → profile.
-- CREATE UNIQUE INDEX profiles_user_id_uidx
--     ON profiles (user_id);

-- Skill containment queries: profile.skills @> '["Python"]'
CREATE INDEX idx_profiles_skills
    ON profiles USING GIN (skills);

-- ---------------------------------------------------------------------------
-- refresh_tokens
-- ---------------------------------------------------------------------------

-- Token validation on every refresh request. Must be fast.
CREATE INDEX idx_refresh_tokens_token_hash
    ON refresh_tokens (token_hash);

-- Family revocation: revoke all tokens in a family on reuse detection.
CREATE INDEX idx_refresh_tokens_family_id
    ON refresh_tokens (family_id);

-- User session listing and revocation.
CREATE INDEX idx_refresh_tokens_user_id
    ON refresh_tokens (user_id);

-- Expiry cleanup cron: DELETE WHERE expires_at < NOW().
CREATE INDEX idx_refresh_tokens_expires_at
    ON refresh_tokens (expires_at);

-- ---------------------------------------------------------------------------
-- job_listings
-- ---------------------------------------------------------------------------

-- -- Global deduplication. ON CONFLICT target for fingerprint upsert.
-- CREATE UNIQUE INDEX job_listings_fingerprint_uidx
--     ON job_listings (fingerprint);

-- Company-based search and filter.
CREATE INDEX idx_job_listings_company
    ON job_listings (company);

-- Skill containment filter on required skills.
CREATE INDEX idx_job_listings_required_skills
    ON job_listings USING GIN (required_skills);

-- Chronological listing and ingestion audit queries.
CREATE INDEX idx_job_listings_created_at
    ON job_listings (created_at);

-- Listing expiration cleanup cron.
CREATE INDEX idx_job_listings_expires_at
    ON job_listings (expires_at);

-- ---------------------------------------------------------------------------
-- user_jobs
-- ---------------------------------------------------------------------------

-- Dedup: a user can track a job listing exactly once.
-- Already created as table constraint UNIQUE; explicit named index for clarity.
-- (The UNIQUE constraint above creates this index implicitly; we document it here.)
-- Composite: dedup + lookup by user.

-- CREATE INDEX user_jobs_user_id_job_listing_id_idx
--     ON user_jobs (user_id, job_listing_id);

-- -- Primary user-facing query: "show me all my tracked jobs."
-- CREATE INDEX user_jobs_user_id_idx
--     ON user_jobs (user_id);

-- Orphan detection for job_listings cleanup cron.
CREATE INDEX idx_user_jobs_job_listing_id
    ON user_jobs (job_listing_id);

-- Filtered status views: "show me my saved jobs."
CREATE INDEX idx_user_jobs_user_status
    ON user_jobs (user_id, status);

-- ---------------------------------------------------------------------------
-- match_scores
-- ---------------------------------------------------------------------------

-- 1:1 lookup: already enforced by UNIQUE constraint on user_job_id.
-- Named index for monitoring/explain plan readability.

-- CREATE INDEX match_scores_user_job_id_idx
--     ON match_scores (user_job_id);

-- "Show me all my scores" without joining through user_jobs.
CREATE INDEX idx_match_scores_user_id
    ON match_scores (user_id);

-- "Show me my best matches": ranked descending by score.
CREATE INDEX idx_match_scores_user_overall_desc
    ON match_scores (user_id, overall_score DESC);

-- ---------------------------------------------------------------------------
-- embeddings
-- ---------------------------------------------------------------------------

-- One embedding per entity (already enforced by UNIQUE constraint).
-- Named index for explain plan readability.
-- CREATE INDEX embeddings_entity_type_entity_id_idx
--     ON embeddings (entity_type, entity_id);

-- ---------------------------------------------------------------------------
-- drafts
-- ---------------------------------------------------------------------------

-- "Show me all my drafts."
CREATE INDEX idx_drafts_user_id
    ON drafts (user_id);

-- "Show me drafts for this specific job."
CREATE INDEX idx_drafts_user_job_id
    ON drafts (user_job_id);

-- Cleanup cron: partial index — only rows with a non-null expiry are eligible.
CREATE INDEX idx_drafts_expires_at
    ON drafts (expires_at)
    WHERE expires_at IS NOT NULL;

-- Dashboard filtered views: "show me my approved drafts."
CREATE INDEX idx_drafts_user_status
    ON drafts (user_id, status);

-- ---------------------------------------------------------------------------
-- applications
-- ---------------------------------------------------------------------------

-- "Show me all my applications."
CREATE INDEX idx_applications_user_id
    ON applications (user_id);

-- Dashboard status filter: "show me my active applications."
CREATE INDEX idx_applications_user_status
    ON applications (user_id, status);

-- ---------------------------------------------------------------------------
-- subscriptions
-- ---------------------------------------------------------------------------

-- 1:1 lookup: already enforced by UNIQUE constraint on user_id.
-- Partial unique indexes for Stripe ID columns.
CREATE UNIQUE INDEX uidx_subscriptions_stripe_customer_id
    ON subscriptions (stripe_customer_id)
    WHERE stripe_customer_id IS NOT NULL;

CREATE UNIQUE INDEX uidx_subscriptions_stripe_subscription_id
    ON subscriptions (stripe_subscription_id)
    WHERE stripe_subscription_id IS NOT NULL;

-- Reconciliation cron: find past_due / cancelled subscriptions.
CREATE INDEX idx_subscriptions_status
    ON subscriptions (status);

-- ---------------------------------------------------------------------------
-- ai_usage_log
-- ---------------------------------------------------------------------------

-- Primary cost aggregation: daily/monthly cost per user.
CREATE INDEX idx_ai_usage_log_user_created_at
    ON ai_usage_log (user_id, created_at);

-- Platform-wide cost aggregation and anomaly detection.
CREATE INDEX idx_ai_usage_log_created_at
    ON ai_usage_log (created_at);

-- Per-provider cost analysis.
CREATE INDEX idx_ai_usage_log_provider_model_created
    ON ai_usage_log (provider, model, created_at);

-- ---------------------------------------------------------------------------
-- stripe_webhook_events
-- ---------------------------------------------------------------------------

-- Retry cron: find failed events only.
CREATE INDEX idx_stripe_webhook_events_failed
    ON stripe_webhook_events (status)
    WHERE status = 'failed';

-- Cleanup and audit queries.
CREATE INDEX idx_stripe_webhook_events_processed_at
    ON stripe_webhook_events (processed_at);

-- ---------------------------------------------------------------------------
-- oauth_tokens
-- ---------------------------------------------------------------------------

-- Lookup path for email send operations.
CREATE INDEX idx_oauth_tokens_user_id
    ON oauth_tokens (user_id);

-- ---------------------------------------------------------------------------
-- deletion_tombstones
-- ---------------------------------------------------------------------------

-- Lookup: "was this user ID ever deleted?"
CREATE INDEX idx_deletion_tombstones_user_id
    ON deletion_tombstones (user_id);

-- Cleanup cron: purge tombstones older than 30 days.
CREATE INDEX idx_deletion_tombstones_purge_after
    ON deletion_tombstones (purge_after);
