import { defineConfig } from "drizzle-kit";

// `drizzle-kit generate` needs no database. Commands that connect (migrate, check against a database)
// read DATABASE_URL_MIGRATOR: the direct, non-pooled connection of the migration role.
const url = process.env.DATABASE_URL_MIGRATOR;

export default defineConfig({
  dialect: "postgresql",
  schema: "./src/db/schema.ts",
  out: "./drizzle",
  schemaFilter: ["content", "audit"],
  strict: true,
  verbose: true,
  ...(url ? { dbCredentials: { url } } : {}),
});
