-- =============================================================================
-- 004_job_tables.sql
-- Jobs domain: job_listings, user_jobs, match_scores
-- =============================================================================

-- ---------------------------------------------------------------------------
-- job_listings
-- Global, user-agnostic job catalog. Shared across all users.
-- Deduplication via content fingerprint.
-- ---------------------------------------------------------------------------

CREATE TABLE job_listings (
    id                  UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    title               VARCHAR(500)    NOT NULL,
    company             VARCHAR(255),
    location            VARCHAR(255),
    work_mode           work_mode,
    seniority_level     seniority_level,
    description         TEXT            NOT NULL,
    required_skills     JSONB           NOT NULL DEFAULT '[]'::jsonb,
    preferred_skills    JSONB           NOT NULL DEFAULT '[]'::jsonb,
    salary_min          INTEGER,
    salary_max          INTEGER,
    salary_currency     VARCHAR(3),
    source_url          VARCHAR(2048),
    source_type         job_source_type NOT NULL,
    fingerprint         VARCHAR(64)     NOT NULL,
    ingested_by         UUID,
    posting_date        DATE,
    expires_at          DATE,
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_job_listings_fingerprint UNIQUE (fingerprint),

    CONSTRAINT fk_job_listings_ingested_by
        FOREIGN KEY (ingested_by)
        REFERENCES users (id)
        ON DELETE SET NULL,

    CONSTRAINT chk_job_listings_salary_range
        CHECK (
            salary_min IS NULL
            OR salary_max IS NULL
            OR salary_min <= salary_max
        ),

    CONSTRAINT chk_job_listings_salary_currency_length
        CHECK (salary_currency IS NULL OR length(salary_currency) = 3),

    CONSTRAINT chk_job_listings_salary_min_positive
        CHECK (salary_min IS NULL OR salary_min >= 0),

    CONSTRAINT chk_job_listings_salary_max_positive
        CHECK (salary_max IS NULL OR salary_max >= 0)
);

CREATE TRIGGER trg_job_listings_updated_at
    BEFORE UPDATE ON job_listings
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();

-- ---------------------------------------------------------------------------
-- user_jobs
-- Bridge table: maps a user to a specific job listing.
-- All downstream entities (match_scores, drafts, applications) hang off this.
-- ---------------------------------------------------------------------------

CREATE TABLE user_jobs (
    id                  UUID                    PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID                    NOT NULL,
    job_listing_id      UUID                    NOT NULL,
    source_type         user_job_source_type    NOT NULL,
    status              user_job_status         NOT NULL DEFAULT 'saved',
    notes               TEXT,
    created_at          TIMESTAMPTZ             NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ             NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_user_jobs_user_listing UNIQUE (user_id, job_listing_id),

    CONSTRAINT fk_user_jobs_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_user_jobs_job_listing
        FOREIGN KEY (job_listing_id)
        REFERENCES job_listings (id)
        ON DELETE CASCADE
);

CREATE TRIGGER trg_user_jobs_updated_at
    BEFORE UPDATE ON user_jobs
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();
-- ---------------------------------------------------------------------------
-- match_scores
-- AI-generated match quality assessment per user-job pair.
-- One score per user_job (enforced via UNIQUE). Re-score = delete + insert.
-- ---------------------------------------------------------------------------

CREATE TABLE match_scores (
    id                  UUID                    PRIMARY KEY DEFAULT gen_random_uuid(),
    user_job_id         UUID                    NOT NULL,
    user_id             UUID                    NOT NULL,       -- denormalized
    overall_score       SMALLINT                NOT NULL,
    skills_score        SMALLINT                NOT NULL,
    experience_score    SMALLINT                NOT NULL,
    education_score     SMALLINT                NOT NULL,
    seniority_score     SMALLINT                NOT NULL,
    gap_analysis        JSONB                   NOT NULL DEFAULT '[]'::jsonb,
    recommendation      match_recommendation    NOT NULL,
    prompt_version      VARCHAR(20)             NOT NULL,
    provider            VARCHAR(20)             NOT NULL,
    model               VARCHAR(50)             NOT NULL,
    created_at          TIMESTAMPTZ             NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_match_scores_user_job_id UNIQUE (user_job_id),

    CONSTRAINT fk_match_scores_user_job
        FOREIGN KEY (user_job_id)
        REFERENCES user_jobs (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_match_scores_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT chk_match_scores_overall
        CHECK (overall_score >= 0 AND overall_score <= 100),

    CONSTRAINT chk_match_scores_skills
        CHECK (skills_score >= 0 AND skills_score <= 100),

    CONSTRAINT chk_match_scores_experience
        CHECK (experience_score >= 0 AND experience_score <= 100),

    CONSTRAINT chk_match_scores_education
        CHECK (education_score >= 0 AND education_score <= 100),

    CONSTRAINT chk_match_scores_seniority
        CHECK (seniority_score >= 0 AND seniority_score <= 100)
);