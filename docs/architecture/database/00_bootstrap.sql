-- Dishverse Phase 2.6B design: bootstrap. Run once by the database administrator
-- (on Neon: the project owner role). Everything after this file runs as dv_owner.
-- Checked in a disposable local PostgreSQL 16 database only. Not a migration.

-- Roles. Passwords and LOGIN are set outside version control.
DO $$ BEGIN
  CREATE ROLE dv_owner NOLOGIN;        -- owns every object; used by migrations and controlled operations
  CREATE ROLE dv_editor NOLOGIN;       -- local TypeScript editorial scripts
  CREATE ROLE dv_web_reader NOLOGIN;   -- the public website
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- Extensions live in their own schema so that no writable schema sits on any search_path.
CREATE SCHEMA IF NOT EXISTS ext;
REVOKE ALL ON SCHEMA ext FROM PUBLIC;
GRANT USAGE ON SCHEMA ext TO dv_owner, dv_editor, dv_web_reader;
CREATE EXTENSION IF NOT EXISTS pg_trgm  SCHEMA ext;
CREATE EXTENSION IF NOT EXISTS unaccent SCHEMA ext;

-- Nobody but the owner may create objects in public.
REVOKE CREATE ON SCHEMA public FROM PUBLIC;

-- The owner role builds the application schemas.
DO $$ BEGIN
  EXECUTE format('GRANT CREATE ON DATABASE %I TO dv_owner', current_database());
END $$;
