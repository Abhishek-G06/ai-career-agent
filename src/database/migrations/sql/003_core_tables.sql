-- ============================================================
-- 003_core_tables.sql
-- ============================================================

-- Reusable trigger function for updated_at columns.
-- Applied to every mutable table via per-table triggers below.
CREATE OR REPLACE FUNCTION trigger_set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- -------------------------------------------------------
-- users
-- -------------------------------------------------------
CREATE TABLE users (
    id              UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    email           VARCHAR(255)    NOT NULL,
    password_hash   VARCHAR(255)    NOT NULL,
    email_verified  BOOLEAN         NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_users_email UNIQUE (email)
);

CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();


-- -------------------------------------------------------
-- profiles
-- -------------------------------------------------------
CREATE TABLE profiles (
    id                  UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID            NOT NULL,
    full_name           VARCHAR(255),
    headline            VARCHAR(500),
    location_city       VARCHAR(100),
    location_country    VARCHAR(3),
    years_experience    SMALLINT,
    skills              JSONB           NOT NULL DEFAULT '[]'::jsonb,
    experience          JSONB           NOT NULL DEFAULT '[]'::jsonb,
    education           JSONB           NOT NULL DEFAULT '[]'::jsonb,
    certifications      JSONB           NOT NULL DEFAULT '[]'::jsonb,
    languages           JSONB           NOT NULL DEFAULT '[]'::jsonb,
    summary             TEXT,
    completeness        SMALLINT        NOT NULL DEFAULT 0,
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_profiles_user_id UNIQUE (user_id),

    CONSTRAINT fk_profiles_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT chk_profiles_completeness
        CHECK (completeness >= 0 AND completeness <= 100),

    CONSTRAINT chk_profiles_years_experience
        CHECK (years_experience IS NULL OR (years_experience >= 0 AND years_experience <= 99)),

    CONSTRAINT chk_profiles_location_country_length
        CHECK (location_country IS NULL OR length(location_country) = 3)
);

CREATE TRIGGER trg_profiles_updated_at
    BEFORE UPDATE ON profiles
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();


-- -------------------------------------------------------
-- refresh_tokens
-- -------------------------------------------------------
CREATE TABLE refresh_tokens (
    id                  UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID            NOT NULL,
    token_hash          VARCHAR(64)     NOT NULL,
    family_id           UUID            NOT NULL,
    device_fingerprint  VARCHAR(64),
    geo_country         VARCHAR(3),
    expires_at          TIMESTAMPTZ     NOT NULL,
    revoked_at          TIMESTAMPTZ,
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_refresh_tokens_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE
);