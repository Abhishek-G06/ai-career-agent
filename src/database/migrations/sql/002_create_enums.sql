-- =============================================================================
-- 002_create_enums.sql
-- Create all application-domain enum types
-- =============================================================================

-- ---------------------------------------------------------------------------
-- Job Domain
-- ---------------------------------------------------------------------------

CREATE TYPE work_mode AS ENUM (
    'remote',
    'hybrid',
    'onsite'
);

CREATE TYPE seniority_level AS ENUM (
    'intern',
    'junior',
    'mid',
    'senior',
    'lead',
    'executive'
);

CREATE TYPE job_source_type AS ENUM (
    'paste',
    'url'
);

CREATE TYPE user_job_source_type AS ENUM (
    'paste',
    'url',
    'recommendation'
);

CREATE TYPE user_job_status AS ENUM (
    'saved',
    'matched',
    'applied',
    'archived'
);

-- ---------------------------------------------------------------------------
-- AI / Scoring Domain
-- ---------------------------------------------------------------------------

-- CREATE TYPE ai_provider AS ENUM (
--     'openai',
--     'anthropic',
--     'groq'
-- );

CREATE TYPE match_recommendation AS ENUM (
    'strong_match',
    'good_match',
    'partial_match',
    'weak_match'
);

CREATE TYPE ai_operation AS ENUM (
    'cv_extraction',
    'job_parsing',
    'scoring',
    'draft_generation',
    'classification'
);

CREATE TYPE embedding_entity_type AS ENUM (
    'profile',
    'job_listing'
);

-- ---------------------------------------------------------------------------
-- Draft Domain
-- ---------------------------------------------------------------------------

CREATE TYPE draft_type AS ENUM (
    'cover_letter',
    'email',
    'linkedin_message'
);

CREATE TYPE draft_status AS ENUM (
    'generated',
    'edited',
    'approved',
    'sent'
);

-- ---------------------------------------------------------------------------
-- Application Domain
-- ---------------------------------------------------------------------------

CREATE TYPE application_status AS ENUM (
    'draft',
    'ready',
    'sent',
    'applied',
    'interviewing',
    'offered',
    'rejected',
    'accepted',
    'withdrawn'
);

-- ---------------------------------------------------------------------------
-- Billing Domain
-- ---------------------------------------------------------------------------

CREATE TYPE subscription_plan AS ENUM (
    'free',
    'pro_monthly',
    'pro_annual'
);

CREATE TYPE subscription_status AS ENUM (
    'active',
    'past_due',
    'cancelled',
    'trialing'
);

CREATE TYPE webhook_event_status AS ENUM (
    'processing',
    'processed',
    'failed'
);

-- ---------------------------------------------------------------------------
-- Email / OAuth Domain
-- ---------------------------------------------------------------------------

CREATE TYPE oauth_provider AS ENUM (
    'google',
    'microsoft'
);

-- ---------------------------------------------------------------------------
-- Compliance Domain
-- ---------------------------------------------------------------------------

CREATE TYPE deletion_reason AS ENUM (
    'user_request',
    'account_inactive',
    'admin_action'
);
