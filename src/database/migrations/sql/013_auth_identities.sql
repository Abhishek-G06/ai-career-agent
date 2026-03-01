-- ============================================================
-- 013_auth_identities.sql
-- ============================================================

-- New table for multi-provider authentication
CREATE TABLE auth_identities (
    id                  UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID            NOT NULL,
    provider            VARCHAR(20)     NOT NULL,
    provider_id         VARCHAR(255)    NOT NULL,
    password_hash       VARCHAR(255),
    provider_metadata   JSONB           NOT NULL DEFAULT '{}'::jsonb,
    verified_at         TIMESTAMPTZ,
    last_login_at       TIMESTAMPTZ,
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_auth_identities_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT uq_auth_identities_provider_id
        UNIQUE (provider, provider_id),

    CONSTRAINT chk_auth_identities_password
        CHECK (
            (provider = 'email' AND password_hash IS NOT NULL)
            OR
            (provider != 'email' AND password_hash IS NULL)
        )
);

CREATE INDEX idx_auth_identities_user_id
    ON auth_identities (user_id);

CREATE INDEX idx_auth_identities_provider_user
    ON auth_identities (provider, user_id);

CREATE TRIGGER trg_auth_identities_updated_at
    BEFORE UPDATE ON auth_identities
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();

-- Migrate existing credentials from users → auth_identities
INSERT INTO auth_identities (user_id, provider, provider_id, password_hash, verified_at)
SELECT
    id,
    'email',
    lower(email),
    password_hash,
    CASE WHEN email_verified = true THEN NOW() ELSE NULL END
FROM users
WHERE password_hash IS NOT NULL;

-- Drop the migrated column
ALTER TABLE users DROP COLUMN password_hash;