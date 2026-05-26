-- ============================================================
-- Migration 002: ENUM Types
-- SkillNet Platform
-- ============================================================

-- User account types
CREATE TYPE account_type AS ENUM (
  'business',
  'customer',
  'digital_skill',
  'service_provider'
);

-- Verification levels (escalating trust)
CREATE TYPE verification_level AS ENUM (
  'none',
  'basic',
  'identity',
  'premium'
);

-- Requirement lifecycle status
CREATE TYPE requirement_status AS ENUM (
  'draft',
  'active',
  'in_progress',
  'completed',
  'cancelled',
  'expired'
);

-- Bid / proposal status
CREATE TYPE bid_status AS ENUM (
  'pending',
  'accepted',
  'rejected',
  'withdrawn'
);

-- Chat message content types
CREATE TYPE message_type AS ENUM (
  'text',
  'image',
  'video',
  'audio',
  'file',
  'system'
);

-- In-app notification categories
CREATE TYPE notification_type AS ENUM (
  'new_lead',
  'new_bid',
  'bid_accepted',
  'bid_rejected',
  'new_message',
  'nearby_opportunity',
  'verification_update',
  'review_received',
  'system'
);

-- Provider / business subscription tiers
CREATE TYPE subscription_plan AS ENUM (
  'free',
  'basic',
  'pro',
  'premium'
);

-- Wallet transaction types
CREATE TYPE transaction_type AS ENUM (
  'credit',
  'debit',
  'refund',
  'commission'
);

-- Abuse report categories
CREATE TYPE report_type AS ENUM (
  'spam',
  'scam',
  'fake_account',
  'inappropriate',
  'contact_sharing',
  'other'
);

-- Moderation action types
CREATE TYPE moderation_action AS ENUM (
  'warning',
  'content_removed',
  'account_suspended',
  'account_banned',
  'cleared'
);

-- Requirement urgency levels
CREATE TYPE urgency_level AS ENUM (
  'flexible',
  'within_week',
  'within_3_days',
  'urgent'
);

-- Portfolio item formats
CREATE TYPE portfolio_item_type AS ENUM (
  'image',
  'video',
  'pdf',
  'link'
);
