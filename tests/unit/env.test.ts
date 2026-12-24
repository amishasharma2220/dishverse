import { describe, expect, it } from "vitest";
import { parseServerEnv } from "@/env/schema";

describe("server environment", () => {
  it("accepts a PostgreSQL connection string", () => {
    const env = parseServerEnv({
      NODE_ENV: "test",
      DATABASE_URL_WEB: "postgresql://web:secret@example.invalid/neondb?sslmode=require&channel_binding=require",
    });
    expect(env.DATABASE_URL_WEB.startsWith("postgresql://")).toBe(true);
  });

  it("rejects a missing database URL and names the variable", () => {
    expect(() => parseServerEnv({ NODE_ENV: "test" })).toThrow(/DATABASE_URL_WEB/);
  });

  it("never repeats a bad value in its error", () => {
    const secret = "mysql://user:TOPSECRET@example.invalid/db";
    let message = "";
    try {
      parseServerEnv({ NODE_ENV: "test", DATABASE_URL_WEB: secret });
    } catch (e) {
      message = (e as Error).message;
    }
    expect(message).toMatch(/DATABASE_URL_WEB/);
    expect(message).not.toContain("TOPSECRET");
  });

  it("defaults NODE_ENV to development", () => {
    const env = parseServerEnv({ DATABASE_URL_WEB: "postgres://u:p@example.invalid/db" });
    expect(env.NODE_ENV).toBe("development");
  });
});
