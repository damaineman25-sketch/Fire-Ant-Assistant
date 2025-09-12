DATABASE CREATION :  -- Enable PostGIS (managed hosts may already enable it)
-- CREATE EXTENSION IF NOT EXISTS postgis;

-- Roles
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'user_role') THEN
    CREATE TYPE user_role AS ENUM ('citizen','pro','admin');
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  role user_role NOT NULL DEFAULT 'citizen',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS profiles (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  display_name TEXT,
  phone TEXT,
  indigenous_affiliation TEXT,
  consent_flags JSONB DEFAULT '{}'::jsonb
);

-- Reports
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'report_status') THEN
    CREATE TYPE report_status AS ENUM ('submitted','in_review','validated','rejected','treated');
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reporter_id UUID REFERENCES users(id),
  geom GEOGRAPHY(Point,4326) NOT NULL,
  photo_url TEXT,
  description TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  status report_status NOT NULL DEFAULT 'submitted',
  source TEXT NOT NULL DEFAULT 'citizen' -- citizen|drone|staff
);

CREATE TABLE IF NOT EXISTS report_media (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id UUID REFERENCES reports(id) ON DELETE CASCADE,
  media_url TEXT NOT NULL,
  media_type TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Validation & nests
CREATE TABLE IF NOT EXISTS validations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id UUID REFERENCES reports(id) ON DELETE CASCADE,
  validator_id UUID REFERENCES users(id),
  decision TEXT CHECK (decision IN ('approve','reject')),
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'nest_status') THEN
    CREATE TYPE nest_status AS ENUM ('suspected','confirmed','scheduled','treated','monitoring');
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS nests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id UUID REFERENCES reports(id),
  geom GEOGRAPHY(Point,4326) NOT NULL,
  status nest_status NOT NULL DEFAULT 'suspected',
  confidence NUMERIC(3,2) DEFAULT 0.80,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS treatments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nest_id UUID REFERENCES nests(id) ON DELETE CASCADE,
  team_id UUID REFERENCES users(id),
  method TEXT,
  treated_at TIMESTAMPTZ,
  outcome TEXT
);

-- Drones
CREATE TABLE IF NOT EXISTS drones (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  identifier TEXT UNIQUE NOT NULL,
  operator_id UUID REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS drone_flights (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  drone_id UUID REFERENCES drones(id) ON DELETE CASCADE,
  path GEOGRAPHY(LineString,4326),
  started_at TIMESTAMPTZ,
  ended_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS drone_detections (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  flight_id UUID REFERENCES drone_flights(id) ON DELETE CASCADE,
  geom GEOGRAPHY(Point,4326) NOT NULL,
  confidence NUMERIC(3,2) NOT NULL,
  media_url TEXT,
  algorithm TEXT
);

-- Partners & rewards
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'reward_status') THEN
    CREATE TYPE reward_status AS ENUM ('pending','eligible','claimed','fulfilled');
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS partners (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  contact JSONB
);

CREATE TABLE IF NOT EXISTS rewards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  partner_id UUID REFERENCES partners(id),
  type TEXT,
  status reward_status NOT NULL DEFAULT 'pending',
  qualified_at TIMESTAMPTZ,
  fulfilled_at TIMESTAMPTZ
);

-- Emergency content
CREATE TABLE IF NOT EXISTS emergency_content (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  species TEXT,
  guidance_md TEXT,
  offline_bundle_url TEXT
);

-- Subscriptions & metrics
CREATE TABLE IF NOT EXISTS subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  region GEOGRAPHY(Polygon,4326),
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS progress_metrics (
  day DATE PRIMARY KEY,
  nests_detected INT DEFAULT 0,
  nests_confirmed INT DEFAULT 0,
  nests_treated INT DEFAULT 0
);
