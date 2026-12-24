-- Dishverse database bootstrap. Run ONCE per database by the database administrator
-- (on Neon: neondb_owner), before the first migration. Idempotent.
-- Passwords are never in this file. The administrator sets them afterwards with psql's \password command
-- (for example: \password dv_migrator); the test runner sets a random one for its throwaway database.

DO $$ BEGIN
  -- group roles: own objects / hold privileges, cannot log in
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dv_owner')      THEN CREATE ROLE dv_owner NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dv_editor')     THEN CREATE ROLE dv_editor NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dv_web_reader') THEN CREATE ROLE dv_web_reader NOLOGIN; END IF;
  -- login roles, one per use; each belongs to exactly one group role
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dv_migrator')   THEN CREATE ROLE dv_migrator LOGIN IN ROLE dv_owner; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dv_editor_cli') THEN CREATE ROLE dv_editor_cli LOGIN IN ROLE dv_editor; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dv_web')        THEN CREATE ROLE dv_web LOGIN IN ROLE dv_web_reader; END IF;
END $$;
-- migrations always act as the owner, so every object they create is owned by dv_owner
ALTER ROLE dv_migrator SET role = 'dv_owner';
ALTER ROLE dv_web SET statement_timeout = '5s';

CREATE SCHEMA IF NOT EXISTS ext;
REVOKE ALL ON SCHEMA ext FROM PUBLIC;
GRANT USAGE ON SCHEMA ext TO dv_owner, dv_editor, dv_web_reader;
CREATE EXTENSION IF NOT EXISTS pg_trgm  SCHEMA ext;
CREATE EXTENSION IF NOT EXISTS unaccent SCHEMA ext;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
DO $$ BEGIN EXECUTE format('GRANT CREATE ON DATABASE %I TO dv_owner', current_database()); END $$;
