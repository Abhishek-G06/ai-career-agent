-- =============================================================================
-- 012_vector_indexes.sql
-- HNSW vector indexes on the embeddings table (pgvector)
--
-- Two partial HNSW indexes, one per entity_type, to keep profile and
-- job_listing similarity searches isolated and avoid cross-type interference.
--
-- HNSW parameters:
--   m             = 16   (connections per layer; higher = better recall, more memory)
--   ef_construction = 128 (build-time search depth; higher = better recall, slower build)
--
-- At query time, set:  SET hnsw.ef_search = 100;
-- for the desired recall/latency tradeoff.
--
-- Memory estimate (1536-dim float4, 100K embeddings):
--   Profile vectors: ~600 MB   (100K × 1536 × 4 bytes)
--   Job vectors:     scales linearly with catalog size
-- Consider dedicated pgvector tuning or external vector DB beyond ~500K rows.
--
-- These indexes are created LAST (after all data migrations) because HNSW
-- builds are memory-intensive and slow on large existing datasets.
-- On a fresh database, build time is negligible.
-- =============================================================================

-- ---------------------------------------------------------------------------
-- Partial HNSW: profile embeddings only
-- Used by: profile → job similarity search in the matching engine
-- Filter: entity_type = 'profile'
-- ---------------------------------------------------------------------------

CREATE INDEX idx_embeddings_hnsw_profile
    ON embeddings
    USING hnsw (embedding vector_cosine_ops)
    WITH (m = 16, ef_construction = 128)
    WHERE entity_type = 'profile';

-- ---------------------------------------------------------------------------
-- Partial HNSW: job_listing embeddings only
-- Used by: job → profile similarity search (reverse lookup)
-- Filter: entity_type = 'job_listing'
-- ---------------------------------------------------------------------------

CREATE INDEX idx_embeddings_hnsw_job_listing
    ON embeddings
    USING hnsw (embedding vector_cosine_ops)
    WITH (m = 16, ef_construction = 128)
    WHERE entity_type = 'job_listing';

-- ---------------------------------------------------------------------------
-- Query-time configuration reminder (not part of migration DDL)
-- Run before similarity queries on this session:
--
--   SET hnsw.ef_search = 100;
--
-- Or configure globally in postgresql.conf:
--   hnsw.ef_search = 100
--
-- Typical similarity query pattern:
--
--   SELECT entity_id, embedding <=> $1::vector AS distance
--   FROM embeddings
--   WHERE entity_type = 'job_listing'
--   ORDER BY embedding <=> $1::vector
--   LIMIT 20;
--
-- The partial index WHERE clause must match the query filter exactly for the
-- planner to select the HNSW index. Always include the entity_type predicate.
-- ---------------------------------------------------------------------------
