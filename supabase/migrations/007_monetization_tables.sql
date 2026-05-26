-- ============================================================
-- Migration 007: Monetization Tables
-- subscriptions, wallets, transactions, lead_unlocks, featured_listings
-- SkillNet Platform
-- ============================================================

-- ── subscriptions ─────────────────────────────────────────────────────────────
CREATE TABLE subscriptions (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id          UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  plan             subscription_plan NOT NULL DEFAULT 'free',
  starts_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ends_at          TIMESTAMPTZ,
  is_active        BOOLEAN NOT NULL DEFAULT TRUE,
  payment_id       TEXT,
  payment_gateway  TEXT CHECK (payment_gateway IN ('razorpay', 'stripe', 'manual')),
  amount           DECIMAL(12,2),
  currency         TEXT NOT NULL DEFAULT 'INR',
  auto_renew       BOOLEAN NOT NULL DEFAULT FALSE,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE subscriptions IS 'User subscription plans. Free tier always exists.';

-- Auto-create free subscription on user insert
CREATE OR REPLACE FUNCTION create_default_subscription()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO subscriptions (user_id, plan, is_active)
  VALUES (NEW.id, 'free', TRUE)
  ON CONFLICT DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_create_default_subscription
  AFTER INSERT ON users
  FOR EACH ROW EXECUTE FUNCTION create_default_subscription();

-- ── wallets ───────────────────────────────────────────────────────────────────
CREATE TABLE wallets (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  balance       DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (balance >= 0),
  currency      TEXT NOT NULL DEFAULT 'INR',
  total_earned  DECIMAL(12,2) NOT NULL DEFAULT 0,
  total_spent   DECIMAL(12,2) NOT NULL DEFAULT 0,
  is_frozen     BOOLEAN NOT NULL DEFAULT FALSE,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE wallets IS 'Credit wallet per user. balance CHECK prevents negative.';

-- Auto-create wallet on user insert
CREATE OR REPLACE FUNCTION create_default_wallet()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO wallets (user_id) VALUES (NEW.id) ON CONFLICT DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_create_default_wallet
  AFTER INSERT ON users
  FOR EACH ROW EXECUTE FUNCTION create_default_wallet();

-- ── transactions ──────────────────────────────────────────────────────────────
CREATE TABLE transactions (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  wallet_id        UUID NOT NULL REFERENCES wallets(id) ON DELETE RESTRICT,
  user_id          UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  type             transaction_type NOT NULL,
  amount           DECIMAL(12,2) NOT NULL CHECK (amount > 0),
  balance_after    DECIMAL(12,2) NOT NULL,
  currency         TEXT NOT NULL DEFAULT 'INR',
  description      TEXT,
  reference_id     UUID,
  reference_type   TEXT,
  payment_gateway  TEXT,
  payment_id       TEXT,
  status           TEXT NOT NULL DEFAULT 'completed'
                   CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
  metadata         JSONB NOT NULL DEFAULT '{}',
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE transactions IS 'Immutable ledger of all wallet movements.';

-- ── lead_unlocks ──────────────────────────────────────────────────────────────
CREATE TABLE lead_unlocks (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_id      UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  requirement_id   UUID NOT NULL REFERENCES requirements(id) ON DELETE CASCADE,
  amount_paid      DECIMAL(12,2) NOT NULL DEFAULT 0,
  transaction_id   UUID REFERENCES transactions(id),
  unlocked_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(provider_id, requirement_id)
);

COMMENT ON TABLE lead_unlocks IS 'Tracks which providers paid to unlock which leads.';

-- ── featured_listings ─────────────────────────────────────────────────────────
CREATE TABLE featured_listings (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id          UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  profile_id       UUID REFERENCES profiles(id) ON DELETE CASCADE,
  requirement_id   UUID REFERENCES requirements(id) ON DELETE CASCADE,
  listing_type     TEXT NOT NULL CHECK (listing_type IN ('profile', 'requirement')),
  starts_at        TIMESTAMPTZ NOT NULL,
  ends_at          TIMESTAMPTZ NOT NULL,
  is_active        BOOLEAN NOT NULL DEFAULT TRUE,
  amount_paid      DECIMAL(12,2) NOT NULL,
  transaction_id   UUID REFERENCES transactions(id),
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_featured_target CHECK (
    (profile_id IS NOT NULL AND requirement_id IS NULL) OR
    (requirement_id IS NOT NULL AND profile_id IS NULL)
  )
);

COMMENT ON TABLE featured_listings IS 'Paid boost listings for profiles or requirements.';
