-- =============================================================================
-- 010_compliance_tables.sql
-- Compliance domain: deletion_tombstones for GDPR Article 17
-- =============================================================================

-- ---------------------------------------------------------------------------
-- deletion_tombstones
-- Audit record that a user's data was fully deleted. Contains no PII.
-- No FK on user_id — the referenced user row no longer exists at write time.
-- Tombstones themselves are purged 30 days after creation by a cleanup cron.
-- ---------------------------------------------------------------------------

CREATE TABLE deletion_tombstones (
    id                  UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID            NOT NULL,           -- NO FK: referenced user is already deleted
    deletion_reason     deletion_reason,
    deleted_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    purge_after         TIMESTAMPTZ     NOT NULL DEFAULT (NOW() + INTERVAL '30 days')
);