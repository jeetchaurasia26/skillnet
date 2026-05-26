-- ============================================================
-- Migration 009: Indexes, Triggers, Functions
-- SkillNet Platform
-- ============================================================

-- ── users indexes ─────────────────────────────────────────────────────────────
CREATE INDEX idx_users_firebase_uid   ON users(firebase_uid);
CREATE INDEX idx_users_phone          ON users(phone) WHERE phone IS NOT NULL;
CREATE INDEX idx_users_email          ON users(email) WHERE email IS NOT NULL;
CREATE INDEX idx_users_active         ON users(is_active, deleted_at) WHERE deleted_at IS NULL;

-- ── profiles indexes ──────────────────────────────────────────────────────────
CREATE INDEX idx_profiles_user_id      ON profiles(user_id);
CREATE INDEX idx_profiles_account_type ON profiles(account_type);
CREATE INDEX idx_profiles_location     ON profiles USING GIST(location);
CREATE INDEX idx_profiles_rating       ON profiles(average_rating DESC NULLS LAST);
CREATE INDEX idx_profiles_available    ON profiles(is_available) WHERE is_available = TRUE;
CREATE INDEX idx_profiles_city_state   ON profiles(city, state);
CREATE INDEX idx_profiles_ai_tags      ON profiles USING GIN(ai_tags);

-- ── categories indexes ────────────────────────────────────────────────────────
CREATE INDEX idx_categories_slug   ON categories(slug);
CREATE INDEX idx_categories_group  ON categories(category_group);
CREATE INDEX idx_categories_parent ON categories(parent_id) WHERE parent_id IS NOT NULL;

-- ── provider_services indexes ─────────────────────────────────────────────────
CREATE INDEX idx_pservices_profile  ON provider_services(profile_id);
CREATE INDEX idx_pservices_category ON provider_services(category_id);
CREATE INDEX idx_pservices_active   ON provider_services(profile_id, is_active) WHERE is_active = TRUE;

-- ── requirements indexes ──────────────────────────────────────────────────────
CREATE INDEX idx_req_posted_by    ON requirements(posted_by);
CREATE INDEX idx_req_status       ON requirements(status);
CREATE INDEX idx_req_category     ON requirements(category_id);
CREATE INDEX idx_req_location     ON requirements USING GIST(location);
CREATE INDEX idx_req_created_at   ON requirements(created_at DESC);
CREATE INDEX idx_req_search       ON requirements USING GIN(search_vector);
CREATE INDEX idx_req_ai_tags      ON requirements USING GIN(ai_tags);
CREATE INDEX idx_req_active       ON requirements(status, deleted_at)
  WHERE status = 'active' AND deleted_at IS NULL;
CREATE INDEX idx_req_expires      ON requirements(expires_at)
  WHERE status = 'active';

-- ── bids indexes ──────────────────────────────────────────────────────────────
CREATE INDEX idx_bids_requirement ON bids(requirement_id);
CREATE INDEX idx_bids_bidder      ON bids(bidder_id);
CREATE INDEX idx_bids_status      ON bids(requirement_id, status);

-- ── service_areas indexes ─────────────────────────────────────────────────────
CREATE INDEX idx_sareas_profile ON service_areas(profile_id);
CREATE INDEX idx_sareas_center  ON service_areas USING GIST(center);
CREATE INDEX idx_sareas_active  ON service_areas(is_active) WHERE is_active = TRUE;

-- ── chats indexes ─────────────────────────────────────────────────────────────
CREATE INDEX idx_chats_participants   ON chats USING GIN(participant_ids);
CREATE INDEX idx_chats_last_message   ON chats(last_message_at DESC NULLS LAST);

-- ── messages indexes ──────────────────────────────────────────────────────────
CREATE INDEX idx_messages_chat       ON messages(chat_id);
CREATE INDEX idx_messages_sender     ON messages(sender_id);
CREATE INDEX idx_messages_created    ON messages(chat_id, created_at DESC);
CREATE INDEX idx_messages_unread     ON messages(chat_id, is_read)
  WHERE is_read = FALSE AND is_deleted = FALSE;

-- ── notifications indexes ─────────────────────────────────────────────────────
CREATE INDEX idx_notif_user    ON notifications(user_id);
CREATE INDEX idx_notif_unread  ON notifications(user_id, is_read) WHERE is_read = FALSE;
CREATE INDEX idx_notif_created ON notifications(created_at DESC);

-- ── reviews indexes ───────────────────────────────────────────────────────────
CREATE INDEX idx_reviews_profile  ON reviews(reviewed_profile_id);
CREATE INDEX idx_reviews_reviewer ON reviews(reviewer_id);
CREATE INDEX idx_reviews_active   ON reviews(reviewed_profile_id, is_flagged)
  WHERE is_flagged = FALSE;

-- ── portfolio indexes ─────────────────────────────────────────────────────────
CREATE INDEX idx_portfolio_profile   ON portfolio_items(profile_id);
CREATE INDEX idx_portfolio_featured  ON portfolio_items(profile_id, is_featured);
CREATE INDEX idx_portfolio_order     ON portfolio_items(profile_id, sort_order);

-- ── subscriptions indexes ─────────────────────────────────────────────────────
CREATE INDEX idx_subs_user   ON subscriptions(user_id);
CREATE INDEX idx_subs_active ON subscriptions(user_id, is_active) WHERE is_active = TRUE;

-- ── wallets / transactions indexes ────────────────────────────────────────────
CREATE INDEX idx_wallets_user       ON wallets(user_id);
CREATE INDEX idx_transactions_wallet ON transactions(wallet_id);
CREATE INDEX idx_transactions_user   ON transactions(user_id, created_at DESC);

-- ── lead_unlocks / featured indexes ──────────────────────────────────────────
CREATE INDEX idx_lead_unlocks_provider ON lead_unlocks(provider_id);
CREATE INDEX idx_lead_unlocks_req      ON lead_unlocks(requirement_id);
CREATE INDEX idx_featured_active       ON featured_listings(is_active, ends_at)
  WHERE is_active = TRUE;

-- ── ai_logs indexes ───────────────────────────────────────────────────────────
CREATE INDEX idx_ai_logs_user    ON ai_logs(user_id);
CREATE INDEX idx_ai_logs_feature ON ai_logs(feature, created_at DESC);

-- ================================================================
-- FUNCTIONS & TRIGGERS
-- ================================================================

-- ── auto updated_at ───────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at
  BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_profiles_updated_at
  BEFORE UPDATE ON profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_provider_services_updated_at
  BEFORE UPDATE ON provider_services FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_requirements_updated_at
  BEFORE UPDATE ON requirements FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_bids_updated_at
  BEFORE UPDATE ON bids FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_reviews_updated_at
  BEFORE UPDATE ON reviews FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_verification_updated_at
  BEFORE UPDATE ON verification_records FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_subscriptions_updated_at
  BEFORE UPDATE ON subscriptions FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_wallets_updated_at
  BEFORE UPDATE ON wallets FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ── full-text search vector for requirements ───────────────────────────────────
CREATE OR REPLACE FUNCTION update_requirement_search_vector()
RETURNS TRIGGER AS $$
BEGIN
  NEW.search_vector :=
    setweight(to_tsvector('english', COALESCE(NEW.title, '')), 'A') ||
    setweight(to_tsvector('english', COALESCE(NEW.description, '')), 'B') ||
    setweight(to_tsvector('english', COALESCE(array_to_string(NEW.ai_tags, ' '), '')), 'C');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_requirements_search_vector
  BEFORE INSERT OR UPDATE ON requirements
  FOR EACH ROW EXECUTE FUNCTION update_requirement_search_vector();

-- ── auto increment bid_count on requirements ──────────────────────────────────
CREATE OR REPLACE FUNCTION update_requirement_bid_count()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE requirements SET bid_count = bid_count + 1 WHERE id = NEW.requirement_id;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE requirements SET bid_count = GREATEST(bid_count - 1, 0) WHERE id = OLD.requirement_id;
  END IF;
  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_bid_count
  AFTER INSERT OR DELETE ON bids
  FOR EACH ROW EXECUTE FUNCTION update_requirement_bid_count();

-- ── nearby providers function ─────────────────────────────────────────────────
-- Used by the search feature to find providers within radius_km of a point.
CREATE OR REPLACE FUNCTION nearby_providers(
  lat           DOUBLE PRECISION,
  lng           DOUBLE PRECISION,
  radius_km     DOUBLE PRECISION DEFAULT 10.0,
  p_account_type account_type DEFAULT 'service_provider',
  p_category_id  UUID DEFAULT NULL,
  result_limit   INTEGER DEFAULT 20
)
RETURNS TABLE (
  profile_id    UUID,
  user_id       UUID,
  display_name  TEXT,
  avatar_url    TEXT,
  average_rating DECIMAL,
  total_reviews  INTEGER,
  distance_km   DOUBLE PRECISION,
  is_available  BOOLEAN,
  city          TEXT
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    p.id AS profile_id,
    p.user_id,
    p.display_name,
    p.avatar_url,
    p.average_rating,
    p.total_reviews,
    ST_Distance(p.location::geography, ST_MakePoint(lng, lat)::geography) / 1000.0 AS distance_km,
    p.is_available,
    p.city
  FROM profiles p
  LEFT JOIN provider_services ps ON ps.profile_id = p.id
    AND (p_category_id IS NULL OR ps.category_id = p_category_id)
  WHERE
    p.account_type = p_account_type
    AND p.location IS NOT NULL
    AND ST_DWithin(
      p.location::geography,
      ST_MakePoint(lng, lat)::geography,
      radius_km * 1000  -- convert km → metres
    )
    AND p.is_available = TRUE
  ORDER BY distance_km ASC, p.average_rating DESC
  LIMIT result_limit;
END;
$$ LANGUAGE plpgsql STABLE;

COMMENT ON FUNCTION nearby_providers IS 'PostGIS-powered nearby provider search. Call from Supabase RPC.';
