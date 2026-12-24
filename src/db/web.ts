import "server-only";
import { Pool } from "pg";
import { drizzle } from "drizzle-orm/node-postgres";
import { serverEnv } from "@/env/server";

// The website's only database access: a pooled connection whose login role belongs to
// dv_web_reader, which can read the pub views and run the pub functions and nothing else.
let pool: Pool | undefined;

export function webDb() {
  pool ??= new Pool({
    connectionString: serverEnv().DATABASE_URL_WEB,
    max: 5,
    idleTimeoutMillis: 10_000,
    application_name: "dishverse-web",
  });
  return drizzle(pool);
}
