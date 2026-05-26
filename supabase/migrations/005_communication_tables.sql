-- ============================================================
-- Migration 005: Communication Tables — chats, messages, notifications
-- SkillNet Platform
-- ============================================================

-- ── chats ─────────────────────────────────────────────────────────────────────
CREATE TABLE chats (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  participant_ids       UUID[] NOT NULL,
  requirement_id        UUID REFERENCES requirements(id) ON DELETE SET NULL,
  bid_id                UUID REFERENCES bids(id) ON DELETE SET NULL,
  last_message_at       TIMESTAMPTZ,
  last_message_preview  TEXT,
  is_archived           BOOLEAN NOT NULL DEFAULT FALSE,
  extra_data            JSONB NOT NULL DEFAULT '{}',
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE chats IS 'Chat threads between two participants, optionally linked to a requirement/bid.';
COMMENT ON COLUMN chats.participant_ids IS 'Always exactly 2 user UUIDs. Queried with = ANY().';

-- ── messages ──────────────────────────────────────────────────────────────────
CREATE TABLE messages (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  chat_id             UUID NOT NULL REFERENCES chats(id) ON DELETE CASCADE,
  sender_id           UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  type                message_type NOT NULL DEFAULT 'text',
  content             TEXT,
  file_url            TEXT,
  file_name           TEXT,
  file_size           INTEGER,
  thumbnail_url       TEXT,
  duration_seconds    INTEGER,          -- for audio / video
  is_read             BOOLEAN NOT NULL DEFAULT FALSE,
  read_at             TIMESTAMPTZ,
  -- Moderation
  is_moderated        BOOLEAN NOT NULL DEFAULT FALSE,
  moderation_reason   TEXT,
  contact_detected    BOOLEAN NOT NULL DEFAULT FALSE,
  is_deleted          BOOLEAN NOT NULL DEFAULT FALSE,
  extra_data          JSONB NOT NULL DEFAULT '{}',
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE messages IS 'Individual chat messages with moderation flags.';
COMMENT ON COLUMN messages.contact_detected IS 'TRUE if AI flagged contact info sharing attempt.';
COMMENT ON COLUMN messages.is_moderated IS 'TRUE if content was hidden by moderation system.';

-- ── notifications ─────────────────────────────────────────────────────────────
CREATE TABLE notifications (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  type            notification_type NOT NULL,
  title           TEXT NOT NULL,
  body            TEXT NOT NULL,
  image_url       TEXT,
  action_url      TEXT,
  related_id      UUID,
  related_type    TEXT,
  is_read         BOOLEAN NOT NULL DEFAULT FALSE,
  read_at         TIMESTAMPTZ,
  extra_data      JSONB NOT NULL DEFAULT '{}',
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE notifications IS 'In-app notifications. Also triggers FCM push via Supabase function.';
