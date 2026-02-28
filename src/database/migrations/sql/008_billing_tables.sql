-- =============================================================================
-- 008_billing_tables.sql
-- Billing domain: subscriptions, stripe_webhook_events
-- =============================================================================

-- ---------------------------------------------------------------------------
-- subscriptions
-- Local mirror of Stripe subscription state. One record per user; created at
-- registration with plan = 'free'. Tier-gating reads from this table.
-- ---------------------------------------------------------------------------

CREATE TABLE subscriptions (
    id                          UUID                PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                     UUID                NOT NULL,
    stripe_customer_id          VARCHAR(255),
    stripe_subscription_id      VARCHAR(255),
    plan                        subscription_plan   NOT NULL DEFAULT 'free',
    status                      subscription_status NOT NULL DEFAULT 'active',
    current_period_start        TIMESTAMPTZ,
    current_period_end          TIMESTAMPTZ,
    cancel_at_period_end        BOOLEAN             NOT NULL DEFAULT FALSE,
    created_at                  TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
    updated_at                  TIMESTAMPTZ         NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_subscriptions_user_id UNIQUE (user_id),

    CONSTRAINT fk_subscriptions_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT chk_subscriptions_period_range
        CHECK (
            current_period_start IS NULL
            OR current_period_end IS NULL
            OR current_period_start <= current_period_end
        )
);

CREATE TRIGGER trg_subscriptions_updated_at
    BEFORE UPDATE ON subscriptions
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();

-- ---------------------------------------------------------------------------
-- stripe_webhook_events
-- Idempotency table for Stripe webhook processing.
-- Natural PK: Stripe's own event_id. No UUID.
-- ---------------------------------------------------------------------------

CREATE TABLE stripe_webhook_events (
    event_id        VARCHAR(255)            PRIMARY KEY,    -- Stripe-issued, e.g. evt_...
    event_type      VARCHAR(100)            NOT NULL,
    status          webhook_event_status    NOT NULL DEFAULT 'processing',
    error_message   TEXT,
    processed_at    TIMESTAMPTZ             NOT NULL DEFAULT NOW()
);