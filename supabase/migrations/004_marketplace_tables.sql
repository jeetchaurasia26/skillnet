-- ============================================================
-- Migration 004: Marketplace Tables — requirements, bids, service_areas
-- SkillNet Platform
-- ============================================================

-- ── requirements ──────────────────────────────────────────────────────────────
-- Posted by businesses (digital work) or customers (local services).
CREATE TABLE requirements (
  id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  posted_by               UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  title                   TEXT NOT NULL,
  description             TEXT NOT NULL,
  category_id             UUID REFERENCES categories(id),
  status                  requirement_status NOT NULL DEFAULT 'active',
  urgency                 urgency_level NOT NULL DEFAULT 'flexible',
  budget_min              DECIMAL(12,2),
  budget_max              DECIMAL(12,2),
  budget_currency         TEXT NOT NULL DEFAULT 'INR',
  is_remote               BOOLEAN NOT NULL DEFAULT FALSE,
  location                GEOGRAPHY(Point, 4326),
  city                    TEXT,
  state                   TEXT,
  country                 TEXT NOT NULL DEFAULT 'IN',
  timeline_days           INTEGER,
  deadline_at             TIMESTAMPTZ,
  attachments             TEXT[] NOT NULL DEFAULT '{}',
  -- AI-enriched fields
  ai_tags                 TEXT[] NOT NULL DEFAULT '{}',
  ai_summary              TEXT,
  ai_matched_categories   TEXT[] NOT NULL DEFAULT '{}',
  -- Metrics
  view_count              INTEGER NOT NULL DEFAULT 0,
  bid_count               INTEGER NOT NULL DEFAULT 0,
  -- Full-text search vector (auto-updated via trigger)
  search_vector           TSVECTOR,
  extra_data              JSONB NOT NULL DEFAULT '{}',
  expires_at              TIMESTAMPTZ NOT NULL DEFAULT NOW() + INTERVAL '30 days',
  created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at              TIMESTAMPTZ
);

COMMENT ON TABLE requirements IS 'Work requirements posted by businesses and customers.';
COMMENT ON COLUMN requirements.location IS 'PostGIS point; NULL means remote-only requirement.';
COMMENT ON COLUMN requirements.search_vector IS 'Auto-updated by trigger for full-text search.';

-- ── bids ──────────────────────────────────────────────────────────────────────
-- Proposals submitted by providers against requirements.
CREATE TABLE bids (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  requirement_id    UUID NOT NULL REFERENCES requirements(id) ON DELETE CASCADE,
  bidder_id         UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  bidder_profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
  status            bid_status NOT NULL DEFAULT 'pending',
  proposed_amount   DECIMAL(12,2) NOT NULL,
  currency          TEXT NOT NULL DEFAULT 'INR',
  cover_message     TEXT NOT NULL,
  delivery_days     INTEGER,
  attachments       TEXT[] NOT NULL DEFAULT '{}',
  -- AI scoring
  ai_score          DECIMAL(5,2),
  is_shortlisted    BOOLEAN NOT NULL DEFAULT FALSE,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  -- One bid per provider per requirement
  UNIQUE(requirement_id, bidder_id)
);

COMMENT ON TABLE bids IS 'Provider proposals on requirements. One per provider per requirement.';

-- ── service_areas ─────────────────────────────────────────────────────────────
-- Geographic service radius for local service providers.
CREATE TABLE service_areas (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id  UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  center      GEOGRAPHY(Point, 4326) NOT NULL,
  radius_km   DECIMAL(8,2) NOT NULL DEFAULT 10.0,
  city        TEXT,
  state       TEXT,
  country     TEXT NOT NULL DEFAULT 'IN',
  is_active   BOOLEAN NOT NULL DEFAULT TRUE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE service_areas IS 'Geofence service radius for local providers (PostGIS).';
