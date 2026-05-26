-- ============================================================
-- Migration 006: Trust Tables — reviews, verification_records, reports, moderation_logs
-- SkillNet Platform
-- ============================================================

-- ── reviews ───────────────────────────────────────────────────────────────────
CREATE TABLE reviews (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reviewer_id           UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  reviewed_user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  reviewed_profile_id   UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  requirement_id        UUID REFERENCES requirements(id) ON DELETE SET NULL,
  rating_overall        DECIMAL(2,1) NOT NULL CHECK (rating_overall BETWEEN 1 AND 5),
  rating_quality        DECIMAL(2,1) CHECK (rating_quality BETWEEN 1 AND 5),
  rating_communication  DECIMAL(2,1) CHECK (rating_communication BETWEEN 1 AND 5),
  rating_punctuality    DECIMAL(2,1) CHECK (rating_punctuality BETWEEN 1 AND 5),
  rating_value          DECIMAL(2,1) CHECK (rating_value BETWEEN 1 AND 5),
  review_text           TEXT,
  is_verified           BOOLEAN NOT NULL DEFAULT FALSE,
  is_flagged            BOOLEAN NOT NULL DEFAULT FALSE,
  helpful_count         INTEGER NOT NULL DEFAULT 0,
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  -- One review per reviewer per profile per job
  UNIQUE(reviewer_id, reviewed_profile_id, requirement_id)
);

COMMENT ON TABLE reviews IS 'Star ratings + text reviews after job completion.';

-- Trigger: update profile average_rating after review insert/update/delete
CREATE OR REPLACE FUNCTION update_profile_rating()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE profiles
  SET
    average_rating = (
      SELECT COALESCE(AVG(rating_overall), 0)
      FROM reviews
      WHERE reviewed_profile_id = COALESCE(NEW.reviewed_profile_id, OLD.reviewed_profile_id)
        AND is_flagged = FALSE
    ),
    total_reviews = (
      SELECT COUNT(*)
      FROM reviews
      WHERE reviewed_profile_id = COALESCE(NEW.reviewed_profile_id, OLD.reviewed_profile_id)
        AND is_flagged = FALSE
    )
  WHERE id = COALESCE(NEW.reviewed_profile_id, OLD.reviewed_profile_id);
  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_profile_rating
  AFTER INSERT OR UPDATE OR DELETE ON reviews
  FOR EACH ROW EXECUTE FUNCTION update_profile_rating();

-- ── verification_records ──────────────────────────────────────────────────────
CREATE TABLE verification_records (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id             UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  level               verification_level NOT NULL,
  -- Basic
  phone_verified      BOOLEAN NOT NULL DEFAULT FALSE,
  email_verified      BOOLEAN NOT NULL DEFAULT FALSE,
  -- Aadhaar (via Digio API)
  aadhaar_number_hash TEXT,             -- SHA-256 of Aadhaar number, never plain
  aadhaar_front_url   TEXT,             -- Firebase Storage URL
  aadhaar_back_url    TEXT,
  aadhaar_name        TEXT,             -- Name extracted via OCR
  aadhaar_dob         DATE,
  digio_request_id    TEXT,
  digio_status        TEXT,
  -- Govt ID (passport, driving licence, etc.)
  govt_id_type        TEXT,
  govt_id_url         TEXT,
  -- Selfie
  selfie_url          TEXT,
  -- Outcome
  verified_at         TIMESTAMPTZ,
  verified_by         TEXT NOT NULL DEFAULT 'system',
  rejection_reason    TEXT,
  extra_data          JSONB NOT NULL DEFAULT '{}',
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE verification_records IS 'Multi-level identity verification records per user.';
COMMENT ON COLUMN verification_records.aadhaar_number_hash IS 'SHA-256 hash only — never store plain Aadhaar number.';

-- Trigger: sync verification_level to users table when verification is approved
CREATE OR REPLACE FUNCTION sync_verification_level()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.verified_at IS NOT NULL AND OLD.verified_at IS NULL THEN
    UPDATE users SET verification_level = NEW.level WHERE id = NEW.user_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sync_verification_level
  AFTER UPDATE ON verification_records
  FOR EACH ROW EXECUTE FUNCTION sync_verification_level();

-- ── reports ───────────────────────────────────────────────────────────────────
CREATE TABLE reports (
  id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reporter_id             UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  reported_user_id        UUID REFERENCES users(id) ON DELETE CASCADE,
  reported_content_id     UUID,
  reported_content_type   TEXT,         -- 'requirement'/'message'/'profile'/'bid'
  report_type             report_type NOT NULL,
  description             TEXT,
  evidence_urls           TEXT[] NOT NULL DEFAULT '{}',
  status                  TEXT NOT NULL DEFAULT 'pending'
                          CHECK (status IN ('pending', 'reviewing', 'resolved', 'dismissed')),
  resolved_by             UUID REFERENCES users(id),
  resolved_at             TIMESTAMPTZ,
  resolution_note         TEXT,
  created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE reports IS 'User-submitted abuse, spam, and scam reports.';

-- ── moderation_logs ───────────────────────────────────────────────────────────
CREATE TABLE moderation_logs (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id             UUID REFERENCES users(id) ON DELETE SET NULL,
  content_id          UUID,
  content_type        TEXT,
  action              moderation_action NOT NULL,
  reason              TEXT NOT NULL,
  performed_by        TEXT NOT NULL DEFAULT 'ai_system',
  performed_by_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  metadata            JSONB NOT NULL DEFAULT '{}',
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE moderation_logs IS 'Audit trail for all AI and human moderation actions.';
