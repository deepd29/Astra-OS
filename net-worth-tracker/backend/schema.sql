-- Astra OS / Personal Net Worth Tracker
-- PostgreSQL schema for the production persistence layer.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT NOT NULL UNIQUE,
  display_name TEXT,
  base_currency CHAR(3) NOT NULL DEFAULT 'INR',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE asset_accounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('cash','mutual_fund','stock','bond_fd','gold','real_estate','insurance','other')),
  institution TEXT,
  currency CHAR(3) NOT NULL DEFAULT 'INR',
  current_value NUMERIC(20,2) NOT NULL DEFAULT 0 CHECK (current_value >= 0),
  is_liquid BOOLEAN NOT NULL DEFAULT FALSE,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE liabilities (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('home_loan','vehicle_loan','personal_loan','education_loan','credit_card','other')),
  institution TEXT,
  currency CHAR(3) NOT NULL DEFAULT 'INR',
  outstanding_value NUMERIC(20,2) NOT NULL DEFAULT 0 CHECK (outstanding_value >= 0),
  interest_rate NUMERIC(8,4),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE net_worth_snapshots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  snapshot_date DATE NOT NULL,
  total_assets NUMERIC(20,2) NOT NULL,
  total_liabilities NUMERIC(20,2) NOT NULL,
  net_worth NUMERIC(20,2) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, snapshot_date)
);

CREATE INDEX idx_asset_accounts_user ON asset_accounts(user_id);
CREATE INDEX idx_liabilities_user ON liabilities(user_id);
CREATE INDEX idx_snapshots_user_date ON net_worth_snapshots(user_id, snapshot_date DESC);

CREATE VIEW user_net_worth AS
SELECT
  u.id AS user_id,
  COALESCE(a.total_assets, 0) AS total_assets,
  COALESCE(l.total_liabilities, 0) AS total_liabilities,
  COALESCE(a.total_assets, 0) - COALESCE(l.total_liabilities, 0) AS net_worth
FROM users u
LEFT JOIN (
  SELECT user_id, SUM(current_value) total_assets FROM asset_accounts GROUP BY user_id
) a ON a.user_id = u.id
LEFT JOIN (
  SELECT user_id, SUM(outstanding_value) total_liabilities FROM liabilities GROUP BY user_id
) l ON l.user_id = u.id;
