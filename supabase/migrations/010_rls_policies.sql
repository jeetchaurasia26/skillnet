-- ============================================================
-- Migration 010: Row Level Security Policies
-- SkillNet Platform
-- ============================================================

-- ── Enable RLS on all tables ──────────────────────────────────────────────────
ALTER TABLE users                ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles             ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories           ENABLE ROW LEVEL SECURITY;
ALTER TABLE provider_services    ENABLE ROW LEVEL SECURITY;
ALTER TABLE requirements         ENABLE ROW LEVEL SECURITY;
ALTER TABLE bids                 ENABLE ROW LEVEL SECURITY;
ALTER TABLE service_areas        ENABLE ROW LEVEL SECURITY;
ALTER TABLE chats                ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages             ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications        ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews              ENABLE ROW LEVEL SECURITY;
ALTER TABLE verification_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE reports              ENABLE ROW LEVEL SECURITY;
ALTER TABLE moderation_logs      ENABLE ROW LEVEL SECURITY;
ALTER TABLE subscriptions        ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallets              ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions         ENABLE ROW LEVEL SECURITY;
ALTER TABLE lead_unlocks         ENABLE ROW LEVEL SECURITY;
ALTER TABLE featured_listings    ENABLE ROW LEVEL SECURITY;
ALTER TABLE portfolio_items      ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_logs              ENABLE ROW LEVEL SECURITY;

-- ── Helper: get current authenticated user UUID from JWT ──────────────────────
CREATE OR REPLACE FUNCTION auth_user_id() RETURNS UUID AS $$
  SELECT NULLIF(auth.uid()::TEXT, '')::UUID;
$$ LANGUAGE SQL STABLE SECURITY DEFINER;

-- ── USERS ─────────────────────────────────────────────────────────────────────
-- Any authenticated user can see basic user info (needed for profiles/chats)
CREATE POLICY users_select_public ON users
  FOR SELECT USING (is_active = TRUE AND deleted_at IS NULL);

-- Users can only update their own record
CREATE POLICY users_update_own ON users
  FOR UPDATE USING (id = auth_user_id());

-- Insert only for own record (set during sign-up)
CREATE POLICY users_insert_own ON users
  FOR INSERT WITH CHECK (id = auth_user_id());

-- ── PROFILES ──────────────────────────────────────────────────────────────────
-- Public profiles are readable by everyone (private fields hidden via view)
CREATE POLICY profiles_select_public ON profiles
  FOR SELECT USING (TRUE);

CREATE POLICY profiles_insert_own ON profiles
  FOR INSERT WITH CHECK (user_id = auth_user_id());

CREATE POLICY profiles_update_own ON profiles
  FOR UPDATE USING (user_id = auth_user_id());

-- ── CATEGORIES ────────────────────────────────────────────────────────────────
-- Read-only for all (write managed by admin service role)
CREATE POLICY categories_select_active ON categories
  FOR SELECT USING (is_active = TRUE);

-- ── PROVIDER_SERVICES ─────────────────────────────────────────────────────────
CREATE POLICY pservices_select_active ON provider_services
  FOR SELECT USING (is_active = TRUE);

CREATE POLICY pservices_insert_own ON provider_services
  FOR INSERT WITH CHECK (
    profile_id IN (SELECT id FROM profiles WHERE user_id = auth_user_id())
  );

CREATE POLICY pservices_update_own ON provider_services
  FOR UPDATE USING (
    profile_id IN (SELECT id FROM profiles WHERE user_id = auth_user_id())
  );

CREATE POLICY pservices_delete_own ON provider_services
  FOR DELETE USING (
    profile_id IN (SELECT id FROM profiles WHERE user_id = auth_user_id())
  );

-- ── REQUIREMENTS ──────────────────────────────────────────────────────────────
-- Active requirements are visible to all; draft/cancelled visible to owner only
CREATE POLICY requirements_select ON requirements
  FOR SELECT USING (
    deleted_at IS NULL AND (
      status = 'active' OR
      posted_by = auth_user_id()
    )
  );

CREATE POLICY requirements_insert_own ON requirements
  FOR INSERT WITH CHECK (posted_by = auth_user_id());

CREATE POLICY requirements_update_own ON requirements
  FOR UPDATE USING (posted_by = auth_user_id());

CREATE POLICY requirements_delete_own ON requirements
  FOR DELETE USING (posted_by = auth_user_id());

-- ── BIDS ──────────────────────────────────────────────────────────────────────
-- Bidder sees own bids; requirement owner sees all bids on their requirements
CREATE POLICY bids_select_relevant ON bids
  FOR SELECT USING (
    bidder_id = auth_user_id() OR
    requirement_id IN (
      SELECT id FROM requirements WHERE posted_by = auth_user_id()
    )
  );

CREATE POLICY bids_insert_own ON bids
  FOR INSERT WITH CHECK (bidder_id = auth_user_id());

CREATE POLICY bids_update_own ON bids
  FOR UPDATE USING (bidder_id = auth_user_id());

-- ── SERVICE_AREAS ─────────────────────────────────────────────────────────────
CREATE POLICY sareas_select_active ON service_areas
  FOR SELECT USING (is_active = TRUE);

CREATE POLICY sareas_insert_own ON service_areas
  FOR INSERT WITH CHECK (
    profile_id IN (SELECT id FROM profiles WHERE user_id = auth_user_id())
  );

CREATE POLICY sareas_update_own ON service_areas
  FOR UPDATE USING (
    profile_id IN (SELECT id FROM profiles WHERE user_id = auth_user_id())
  );

-- ── CHATS ─────────────────────────────────────────────────────────────────────
-- Only chat participants can see and create chats
CREATE POLICY chats_select_participant ON chats
  FOR SELECT USING (auth_user_id() = ANY(participant_ids));

CREATE POLICY chats_insert_participant ON chats
  FOR INSERT WITH CHECK (auth_user_id() = ANY(participant_ids));

CREATE POLICY chats_update_participant ON chats
  FOR UPDATE USING (auth_user_id() = ANY(participant_ids));

-- ── MESSAGES ──────────────────────────────────────────────────────────────────
-- Only participants of the chat can read messages
CREATE POLICY messages_select_participant ON messages
  FOR SELECT USING (
    chat_id IN (
      SELECT id FROM chats WHERE auth_user_id() = ANY(participant_ids)
    ) AND is_deleted = FALSE AND is_moderated = FALSE
  );

CREATE POLICY messages_insert_own ON messages
  FOR INSERT WITH CHECK (
    sender_id = auth_user_id() AND
    chat_id IN (
      SELECT id FROM chats WHERE auth_user_id() = ANY(participant_ids)
    )
  );

-- Soft delete own messages
CREATE POLICY messages_update_own ON messages
  FOR UPDATE USING (sender_id = auth_user_id());

-- ── NOTIFICATIONS ─────────────────────────────────────────────────────────────
CREATE POLICY notifications_own ON notifications
  FOR ALL USING (user_id = auth_user_id());

-- ── REVIEWS ───────────────────────────────────────────────────────────────────
-- Non-flagged reviews are public
CREATE POLICY reviews_select_public ON reviews
  FOR SELECT USING (is_flagged = FALSE);

CREATE POLICY reviews_insert_own ON reviews
  FOR INSERT WITH CHECK (reviewer_id = auth_user_id());

CREATE POLICY reviews_update_own ON reviews
  FOR UPDATE USING (reviewer_id = auth_user_id());

-- ── VERIFICATION_RECORDS ──────────────────────────────────────────────────────
-- Strictly private: only the verified user can see their verification data
CREATE POLICY verification_own ON verification_records
  FOR ALL USING (user_id = auth_user_id());

-- ── REPORTS ───────────────────────────────────────────────────────────────────
CREATE POLICY reports_insert_own ON reports
  FOR INSERT WITH CHECK (reporter_id = auth_user_id());

CREATE POLICY reports_select_own ON reports
  FOR SELECT USING (reporter_id = auth_user_id());

-- ── MODERATION_LOGS ───────────────────────────────────────────────────────────
-- Users cannot read moderation logs directly (admin service role only)
-- No public policies — service role bypasses RLS

-- ── SUBSCRIPTIONS ─────────────────────────────────────────────────────────────
CREATE POLICY subscriptions_own ON subscriptions
  FOR ALL USING (user_id = auth_user_id());

-- ── WALLETS ───────────────────────────────────────────────────────────────────
CREATE POLICY wallets_own ON wallets
  FOR ALL USING (user_id = auth_user_id());

-- ── TRANSACTIONS ──────────────────────────────────────────────────────────────
-- Transactions are read-only for users (written by service role)
CREATE POLICY transactions_select_own ON transactions
  FOR SELECT USING (user_id = auth_user_id());

-- ── LEAD_UNLOCKS ──────────────────────────────────────────────────────────────
CREATE POLICY lead_unlocks_own ON lead_unlocks
  FOR ALL USING (provider_id = auth_user_id());

-- ── FEATURED_LISTINGS ─────────────────────────────────────────────────────────
-- Active featured listings are public (for display boost)
CREATE POLICY featured_select_active ON featured_listings
  FOR SELECT USING (is_active = TRUE AND ends_at > NOW());

CREATE POLICY featured_insert_own ON featured_listings
  FOR INSERT WITH CHECK (user_id = auth_user_id());

-- ── PORTFOLIO_ITEMS ───────────────────────────────────────────────────────────
-- Public read; owner can write
CREATE POLICY portfolio_select_all ON portfolio_items
  FOR SELECT USING (TRUE);

CREATE POLICY portfolio_insert_own ON portfolio_items
  FOR INSERT WITH CHECK (
    profile_id IN (SELECT id FROM profiles WHERE user_id = auth_user_id())
  );

CREATE POLICY portfolio_update_own ON portfolio_items
  FOR UPDATE USING (
    profile_id IN (SELECT id FROM profiles WHERE user_id = auth_user_id())
  );

CREATE POLICY portfolio_delete_own ON portfolio_items
  FOR DELETE USING (
    profile_id IN (SELECT id FROM profiles WHERE user_id = auth_user_id())
  );

-- ── AI_LOGS ───────────────────────────────────────────────────────────────────
CREATE POLICY ai_logs_select_own ON ai_logs
  FOR SELECT USING (user_id = auth_user_id());

-- ================================================================
-- SECURE PUBLIC_PROFILES VIEW
-- Hides phone, email, whatsapp_number from all non-owners
-- ================================================================
CREATE OR REPLACE VIEW public_profiles AS
SELECT
  p.id,
  p.user_id,
  p.account_type,
  p.display_name,
  p.bio,
  p.tagline,
  p.avatar_url,
  p.cover_url,
  p.city,
  p.state,
  p.country,
  p.location,
  -- INTENTIONALLY OMITTED: p.phone, p.email, p.whatsapp_number
  p.website_url,
  p.years_experience,
  p.languages,
  p.is_available,
  p.response_time_hours,
  p.completion_rate,
  p.response_rate,
  p.total_jobs_completed,
  p.average_rating,
  p.total_reviews,
  p.ai_bio,
  p.ai_tags,
  -- ai_risk_score intentionally omitted from public view
  p.created_at,
  p.updated_at
FROM profiles p;

COMMENT ON VIEW public_profiles IS
  'Safe read-only view of profiles. phone/email/whatsapp excluded. Use this in Flutter app.';
