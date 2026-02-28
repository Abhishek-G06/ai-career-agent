-- =============================================================================
-- 006_draft_tables.sql
-- Drafts domain: AI-generated application materials with tier-based retention.
-- =============================================================================

-- ---------------------------------------------------------------------------
-- drafts
-- AI-generated cover letters, emails, and LinkedIn messages.
-- expires_at is NULL for Pro users; created_at + 14 days for Free users.
-- Cleanup cron runs every 15 minutes: DELETE WHERE expires_at < NOW().
-- ---------------------------------------------------------------------------

CREATE TABLE drafts (
    id                      UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID            NOT NULL,       -- denormalized
    user_job_id             UUID            NOT NULL,
    match_score_id          UUID,
    draft_type              draft_type      NOT NULL,
    subject_line            VARCHAR(300),
    body                    TEXT            NOT NULL,
    ai_disclosure           TEXT,
    status                  draft_status    NOT NULL DEFAULT 'generated',
    hallucination_flags     JSONB           NOT NULL DEFAULT '[]'::jsonb,
    prompt_version          VARCHAR(20)     NOT NULL,
    provider                VARCHAR(20)     NOT NULL,
    model                   VARCHAR(50)     NOT NULL,
    version                 SMALLINT        NOT NULL DEFAULT 1,
    expires_at              TIMESTAMPTZ,    -- NULL = unlimited (Pro); non-NULL = auto-delete (Free)
    created_at              TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_drafts_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_drafts_user_job
        FOREIGN KEY (user_job_id)
        REFERENCES user_jobs (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_drafts_match_score
        FOREIGN KEY (match_score_id)
        REFERENCES match_scores (id)
        ON DELETE SET NULL,

    CONSTRAINT chk_drafts_version_positive
        CHECK (version >= 1)
);

CREATE TRIGGER trg_drafts_updated_at
    BEFORE UPDATE ON drafts
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();