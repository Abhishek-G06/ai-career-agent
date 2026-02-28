-- =============================================================================
-- 009_email_tables.sql
-- Email domain: oauth_tokens for email provider OAuth integration
-- =============================================================================

-- ---------------------------------------------------------------------------
-- oauth_tokens
-- AES-256-GCM encrypted OAuth tokens for email provider access.
-- One connection per provider per user (enforced via UNIQUE).
-- Raw tokens are never stored; only encrypted BYTEA values.
-- ---------------------------------------------------------------------------

CREATE TABLE oauth_tokens (
    id                          UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                     UUID            NOT NULL,
    provider                    oauth_provider  NOT NULL,
    encrypted_access_token      BYTEA           NOT NULL,
    encrypted_refresh_token     BYTEA           NOT NULL,
    token_expires_at            TIMESTAMPTZ,
    scopes                      VARCHAR(500),
    email_address               VARCHAR(255),
    created_at                  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at                  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_oauth_tokens_user_provider UNIQUE (user_id, provider),

    CONSTRAINT fk_oauth_tokens_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE
);

CREATE TRIGGER trg_oauth_tokens_updated_at
    BEFORE UPDATE ON oauth_tokens
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();