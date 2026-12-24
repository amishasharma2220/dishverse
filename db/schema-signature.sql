-- Structural signature of the migrated database (names of constraints and indexes ignored, bodies hashed).
-- scripts/db/test.sh compares it with db/schema-signature.txt; regenerate that file only with a reviewed migration.
SELECT 'col ' || c.relname || '.' || a.attname || ' ' || format_type(a.atttypid, a.atttypmod)
       || CASE WHEN a.attnotnull THEN ' NOT NULL' ELSE '' END
       || coalesce(' DEFAULT ' || CASE WHEN a.attgenerated = '' THEN pg_get_expr(d.adbin, d.adrelid) END, '')
       || coalesce(' GENERATED ' || CASE WHEN a.attgenerated <> '' THEN pg_get_expr(d.adbin, d.adrelid) END, '')
       || CASE WHEN a.attidentity <> '' THEN ' IDENTITY ' || a.attidentity::text ELSE '' END
  FROM pg_attribute a JOIN pg_class c ON c.oid = a.attrelid JOIN pg_namespace n ON n.oid = c.relnamespace
  LEFT JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
 WHERE n.nspname IN ('content','audit') AND c.relkind = 'r' AND a.attnum > 0 AND NOT a.attisdropped
UNION ALL
SELECT 'con ' || c.relname || ' ' || x.contype::text || ' ' || regexp_replace(pg_get_constraintdef(x.oid), '\s+', ' ', 'g')
  FROM pg_constraint x JOIN pg_class c ON c.oid = x.conrelid JOIN pg_namespace n ON n.oid = c.relnamespace
 WHERE n.nspname IN ('content','audit') AND c.relkind = 'r' AND x.contype IN ('p','u','f','c')
UNION ALL
SELECT 'idx ' || c.relname || ' ' || regexp_replace(pg_get_indexdef(i.indexrelid), '^CREATE (UNIQUE )?INDEX \S+ ON ', 'CREATE \1INDEX ON ')
  FROM pg_index i JOIN pg_class c ON c.oid = i.indrelid JOIN pg_namespace n ON n.oid = c.relnamespace
 WHERE n.nspname IN ('content','audit','pub') AND c.relkind IN ('r','m')
   AND NOT EXISTS (SELECT 1 FROM pg_constraint k WHERE k.conindid = i.indexrelid AND k.contype IN ('p','u'))
UNION ALL
SELECT 'fn  ' || p.oid::regprocedure::text || CASE WHEN p.prosecdef THEN ' DEFINER' ELSE '' END
       || ' ' || coalesce(array_to_string(p.proconfig, ','), '') || ' body:' || md5(p.prosrc)
  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname IN ('content','pub','audit')
UNION ALL
SELECT 'trg ' || c.relname || ' ' || t.tgname || ' ' || md5(pg_get_triggerdef(t.oid))
  FROM pg_trigger t JOIN pg_class c ON c.oid = t.tgrelid JOIN pg_namespace n ON n.oid = c.relnamespace
 WHERE n.nspname IN ('content','audit') AND NOT t.tgisinternal
UNION ALL
SELECT 'view ' || n.nspname || '.' || c.relname || ' ' || c.relkind::text || ' ' || md5(pg_get_viewdef(c.oid))
  FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
 WHERE n.nspname IN ('content','pub') AND c.relkind IN ('v','m')
UNION ALL
SELECT 'own ' || n.nspname || ' ' || pg_get_userbyid(n.nspowner) FROM pg_namespace n WHERE n.nspname IN ('content','pub','audit','drizzle')
ORDER BY 1;
