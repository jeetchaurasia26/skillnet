-- ============================================================
-- Migration 001: PostgreSQL Extensions
-- SkillNet Platform
-- ============================================================

-- UUID generation
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Cryptographic functions (password hashing, secure tokens)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Geospatial queries (nearby search, service radius)
CREATE EXTENSION IF NOT EXISTS "postgis";

-- Trigram similarity for fuzzy text search
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- Accent-insensitive text search
CREATE EXTENSION IF NOT EXISTS "unaccent";
