-- ============================================================
-- Migration 003: Core Tables — users, profiles, categories, provider_services
-- SkillNet Platform
-- ============================================================

-- ── users ─────────────────────────────────────────────────────────────────────
-- Core auth record. Mirrors Firebase Auth user.
CREATE TABLE users (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  firebase_uid          TEXT UNIQUE NOT NULL,
  phone                 TEXT UNIQUE,
  email                 TEXT UNIQUE,
  full_name             TEXT NOT NULL,
  avatar_url            TEXT,
  account_types         account_type[] NOT NULL DEFAULT '{customer}',
  primary_account_type  account_type NOT NULL DEFAULT 'customer',
  verification_level    verification_level NOT NULL DEFAULT 'none',
  is_active             BOOLEAN NOT NULL DEFAULT TRUE,
  is_banned             BOOLEAN NOT NULL DEFAULT FALSE,
  last_seen_at          TIMESTAMPTZ,
  device_tokens         TEXT[] NOT NULL DEFAULT '{}',
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at            TIMESTAMPTZ
);

COMMENT ON TABLE users IS 'Core user identity table, mirroring Firebase Auth.';
COMMENT ON COLUMN users.phone IS 'Private — never exposed publicly via RLS.';
COMMENT ON COLUMN users.email IS 'Private — never exposed publicly via RLS.';
COMMENT ON COLUMN users.device_tokens IS 'FCM device tokens for push notifications.';

-- ── profiles ──────────────────────────────────────────────────────────────────
-- Extended profile per account type. One user can have multiple profiles
-- (e.g., both customer and service_provider).
CREATE TABLE profiles (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id               UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  account_type          account_type NOT NULL,
  display_name          TEXT NOT NULL,
  bio                   TEXT,
  tagline               TEXT,
  avatar_url            TEXT,
  cover_url             TEXT,
  city                  TEXT,
  state                 TEXT,
  country               TEXT NOT NULL DEFAULT 'IN',
  location              GEOGRAPHY(Point, 4326),
  -- Contact fields: HIDDEN from public via secure view + RLS
  whatsapp_number       TEXT,
  phone                 TEXT,
  email                 TEXT,
  website_url           TEXT,
  social_links          JSONB NOT NULL DEFAULT '{}',
  years_experience      INTEGER,
  languages             TEXT[] NOT NULL DEFAULT '{"English"}',
  is_available          BOOLEAN NOT NULL DEFAULT TRUE,
  response_time_hours   INTEGER NOT NULL DEFAULT 24,
  completion_rate       DECIMAL(5,2) NOT NULL DEFAULT 0,
  response_rate         DECIMAL(5,2) NOT NULL DEFAULT 0,
  total_jobs_completed  INTEGER NOT NULL DEFAULT 0,
  cancellation_count    INTEGER NOT NULL DEFAULT 0,
  average_rating        DECIMAL(3,2) NOT NULL DEFAULT 0,
  total_reviews         INTEGER NOT NULL DEFAULT 0,
  -- AI-generated fields
  ai_bio                TEXT,
  ai_tags               TEXT[] NOT NULL DEFAULT '{}',
  ai_risk_score         DECIMAL(3,2) NOT NULL DEFAULT 0,
  extra_data            JSONB NOT NULL DEFAULT '{}',
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, account_type)
);

COMMENT ON TABLE profiles IS 'Extended user profiles. One per account_type per user.';
COMMENT ON COLUMN profiles.whatsapp_number IS 'PRIVATE — excluded from public_profiles view.';
COMMENT ON COLUMN profiles.phone IS 'PRIVATE — excluded from public_profiles view.';
COMMENT ON COLUMN profiles.email IS 'PRIVATE — excluded from public_profiles view.';
COMMENT ON COLUMN profiles.location IS 'PostGIS point for nearby search (SRID 4326).';

-- ── categories ────────────────────────────────────────────────────────────────
-- Hierarchical service/skill categories.
CREATE TABLE categories (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name            TEXT NOT NULL UNIQUE,
  slug            TEXT NOT NULL UNIQUE,
  description     TEXT,
  icon_name       TEXT,
  parent_id       UUID REFERENCES categories(id),
  category_group  TEXT NOT NULL CHECK (category_group IN ('digital', 'local', 'creative')),
  sort_order      INTEGER NOT NULL DEFAULT 0,
  is_active       BOOLEAN NOT NULL DEFAULT TRUE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE categories IS 'Hierarchical skill/service taxonomy.';

-- Seed top-level categories
INSERT INTO categories (name, slug, description, icon_name, category_group, sort_order) VALUES
  -- Digital
  ('Website Development',  'website-dev',     'Web apps and websites',          'web',         'digital',   1),
  ('App Development',      'app-dev',          'Mobile apps (iOS & Android)',    'smartphone',  'digital',   2),
  ('Graphic Design',       'graphic-design',   'Logos, branding, UI design',     'palette',     'digital',   3),
  ('Video Editing',        'video-editing',    'Video production and editing',   'videocam',    'digital',   4),
  ('SEO & Marketing',      'seo-marketing',    'Search, ads, growth marketing',  'trending_up', 'digital',   5),
  ('CRM & Automation',     'crm-automation',   'CRM setup, workflow automation', 'settings',    'digital',   6),
  ('AI & Data',            'ai-data',          'AI integrations and data work',  'auto_awesome','digital',   7),
  ('Content Writing',      'content-writing',  'Copywriting, blogs, scripts',    'edit',        'digital',   8),

  -- Local
  ('Electrician',    'electrician',    'Electrical work and repairs',     'bolt',           'local', 10),
  ('Plumber',        'plumber',        'Plumbing and pipework',           'plumbing',       'local', 11),
  ('Painter',        'painter',        'House and commercial painting',   'format_paint',   'local', 12),
  ('Carpenter',      'carpenter',      'Furniture and woodwork',          'construction',   'local', 13),
  ('Cleaner',        'cleaner',        'Residential and office cleaning', 'cleaning_services','local',14),
  ('AC Service',     'ac-service',     'AC repair and servicing',         'ac_unit',        'local', 15),
  ('Appliance Repair','appliance-repair','Home appliance repair',         'build',          'local', 16),

  -- Creative
  ('Mehendi Artist',  'mehendi',       'Mehendi for events and bridal',   'spa',         'creative', 20),
  ('Sketch Artist',   'sketch-artist', 'Portraits and custom sketches',   'draw',        'creative', 21),
  ('Photographer',    'photographer',  'Events, portraits, products',     'camera_alt',  'creative', 22),
  ('Choreographer',   'choreographer', 'Dance choreography and teaching', 'music_note',  'creative', 23),
  ('Tutor',           'tutor',         'Academic and skill tutoring',     'school',      'creative', 24),
  ('Handmade Crafts', 'handmade',      'Custom crafts and artworks',      'handyman',    'creative', 25);

-- ── provider_services ─────────────────────────────────────────────────────────
-- Maps a provider profile to categories with pricing.
CREATE TABLE provider_services (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id      UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  category_id     UUID NOT NULL REFERENCES categories(id),
  title           TEXT NOT NULL,
  description     TEXT,
  min_price       DECIMAL(12,2),
  max_price       DECIMAL(12,2),
  price_unit      TEXT NOT NULL DEFAULT 'project'
                  CHECK (price_unit IN ('project', 'hour', 'day', 'month', 'piece')),
  is_negotiable   BOOLEAN NOT NULL DEFAULT TRUE,
  is_active       BOOLEAN NOT NULL DEFAULT TRUE,
  extra_data      JSONB NOT NULL DEFAULT '{}',
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(profile_id, category_id)
);

COMMENT ON TABLE provider_services IS 'Services offered by a provider with pricing.';
