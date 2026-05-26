-- ============================================================
-- Migration 008: Supporting Tables — portfolio_items, ai_logs
-- SkillNet Platform
-- ============================================================

-- ── portfolio_items ───────────────────────────────────────────────────────────
CREATE TABLE portfolio_items (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id       UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  type             portfolio_item_type NOT NULL,
  title            TEXT,
  description      TEXT,
  file_url         TEXT NOT NULL,
  thumbnail_url    TEXT,
  duration_seconds INTEGER,
  sort_order       INTEGER NOT NULL DEFAULT 0,
  is_featured      BOOLEAN NOT NULL DEFAULT FALSE,
  view_count       INTEGER NOT NULL DEFAULT 0,
  extra_data       JSONB NOT NULL DEFAULT '{}',
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE portfolio_items IS 'Provider work samples: images, videos, PDFs, links.';

-- ── ai_logs ───────────────────────────────────────────────────────────────────
CREATE TABLE ai_logs (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID REFERENCES users(id) ON DELETE SET NULL,
  feature         TEXT NOT NULL CHECK (feature IN (
                    'requirement_parse',
                    'matching',
                    'profile_gen',
                    'fraud_detect',
                    'recommendation',
                    'moderation',
                    'pricing_suggest'
                  )),
  model           TEXT NOT NULL,
  input_tokens    INTEGER,
  output_tokens   INTEGER,
  latency_ms      INTEGER,
  success         BOOLEAN NOT NULL DEFAULT TRUE,
  error_message   TEXT,
  input_preview   TEXT,
  output_preview  TEXT,
  metadata        JSONB NOT NULL DEFAULT '{}',
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE ai_logs IS 'Audit log for all AI API calls across features.';
