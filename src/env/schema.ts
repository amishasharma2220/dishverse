import { z } from "zod";

// Connection strings must be PostgreSQL URLs. Values are never logged or echoed.
const postgresUrl = z
  .string()
  .min(1)
  .refine((v) => /^postgres(ql)?:\/\//.test(v), { message: "must be a postgresql:// connection string" });

export const serverEnvSchema = z.object({
  NODE_ENV: z.enum(["development", "test", "production"]).default("development"),
  // Public website: pooled connection, login role that is a member of dv_web_reader only.
  DATABASE_URL_WEB: postgresUrl,
});

export type ServerEnv = z.infer<typeof serverEnvSchema>;

// Report which variables are wrong without repeating their values.
export function parseServerEnv(source: Record<string, string | undefined>): ServerEnv {
  const result = serverEnvSchema.safeParse(source);
  if (!result.success) {
    const problems = result.error.issues.map((i) => `${i.path.join(".") || "(root)"}: ${i.message}`);
    throw new Error(`Invalid server environment:\n- ${problems.join("\n- ")}`);
  }
  return result.data;
}
