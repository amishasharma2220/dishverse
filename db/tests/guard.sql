-- SQL-level guard, run first by every destructive test file (the shell runners have their own guard).
-- Refuses unless this database carries a disposable-test marker and is not a production database.
DO $$
DECLARE marker text := coalesce(shobj_description((SELECT oid FROM pg_database WHERE datname = current_database()), 'pg_database'), '');
        env text;
BEGIN
  IF marker NOT IN ('dishverse-disposable-test-database', 'dishverse-disposable-dev-check') THEN
    RAISE EXCEPTION 'REFUSED: database % has no disposable-test marker; these tests change and delete data', current_database();
  END IF;
  IF to_regclass('content.deployment_environment') IS NOT NULL THEN
    EXECUTE 'SELECT environment FROM content.deployment_environment' INTO env;
    IF coalesce(env, 'production') = 'production' THEN
      RAISE EXCEPTION 'REFUSED: database % is (or defaults to) production', current_database();
    END IF;
  END IF;
END $$;
