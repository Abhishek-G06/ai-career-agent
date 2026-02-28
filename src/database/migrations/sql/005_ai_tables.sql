-- =============================================================================
-- 005_ai_tables.sql
-- AI domain: ai_usage_log, embeddings
-- =============================================================================

-- ---------------------------------------------------------------------------
-- ai_usage_log
-- Per-call cost and token usage tracking for all LLM interactions.
-- Append-only. High write volume — partition candidate on created_at.
-- ---------------------------------------------------------------------------

CREATE TABLE ai_usage_log (
    id                  UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID            NOT NULL,
    operation           ai_operation    NOT NULL,
    provider            VARCHAR(20)     NOT NULL,
    model               VARCHAR(50)     NOT NULL,
    input_tokens        INTEGER         NOT NULL,
    output_tokens       INTEGER         NOT NULL,
    estimated_cost_usd  DECIMAL(10, 6)  NOT NULL,
    latency_ms          INTEGER,
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_ai_usage_log_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT chk_ai_usage_log_input_tokens
        CHECK (input_tokens >= 0),

    CONSTRAINT chk_ai_usage_log_output_tokens
        CHECK (output_tokens >= 0),

    CONSTRAINT chk_ai_usage_log_cost
        CHECK (estimated_cost_usd >= 0),

    CONSTRAINT chk_ai_usage_log_latency
        CHECK (latency_ms IS NULL OR latency_ms >= 0)
);

-- ---------------------------------------------------------------------------
-- embeddings
-- Polymorphic vector storage for profile and job listing embeddings.
-- No foreign keys (polymorphic). Application-enforced referential integrity.
-- Nightly orphan cleanup cron required.
-- ---------------------------------------------------------------------------

CREATE TABLE embeddings (
    id              UUID                    PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_type     embedding_entity_type   NOT NULL,
    entity_id       UUID                    NOT NULL,
    embedding       vector(1536)            NOT NULL,
    source_hash     VARCHAR(64)             NOT NULL,
    model           VARCHAR(50)             NOT NULL,
    created_at      TIMESTAMPTZ             NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_embeddings_entity UNIQUE (entity_type, entity_id)
);