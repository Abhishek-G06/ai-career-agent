-- =============================================================================
-- 007_application_tables.sql
-- Applications domain: full lifecycle tracking for a user's job application.
-- =============================================================================

-- ---------------------------------------------------------------------------
-- applications
-- One application per user-job pair (enforced via UNIQUE on user_job_id).
-- draft_id SET NULL so the application survives draft expiration.
-- send_metadata JSONB is self-contained: preserves send details post-deletion.
-- ---------------------------------------------------------------------------

CREATE TABLE applications (
    id              UUID                PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID                NOT NULL,           -- denormalized
    user_job_id     UUID                NOT NULL,
    draft_id        UUID,
    status          application_status  NOT NULL DEFAULT 'draft',
    applied_at      TIMESTAMPTZ,
    notes           TEXT,
    send_metadata   JSONB,
    created_at      TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ         NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_applications_user_job_id UNIQUE (user_job_id),

    CONSTRAINT fk_applications_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_applications_user_job
        FOREIGN KEY (user_job_id)
        REFERENCES user_jobs (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_applications_draft
        FOREIGN KEY (draft_id)
        REFERENCES drafts (id)
        ON DELETE SET NULL
);

CREATE TRIGGER trg_applications_updated_at
    BEFORE UPDATE ON applications
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();