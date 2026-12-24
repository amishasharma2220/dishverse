CREATE TABLE "content"."deployment_environment" (
	"singleton" boolean PRIMARY KEY DEFAULT true NOT NULL,
	"environment" text NOT NULL,
	"set_at" timestamp with time zone DEFAULT now() NOT NULL,
	"note" text,
	CONSTRAINT "deployment_environment_singleton" CHECK ("content"."deployment_environment"."singleton"),
	CONSTRAINT "deployment_environment_ok" CHECK (environment IN ('development', 'test', 'production'))
);
--> statement-breakpoint
ALTER TABLE "audit"."publication_event" ALTER COLUMN "performed_by" DROP NOT NULL;--> statement-breakpoint
ALTER TABLE "content"."verification_event" ALTER COLUMN "performed_by" DROP NOT NULL;--> statement-breakpoint
ALTER TABLE "content"."claim" ADD COLUMN "is_synthetic" boolean DEFAULT false NOT NULL;--> statement-breakpoint
ALTER TABLE "audit"."publication_event" ADD COLUMN "is_automatic" boolean DEFAULT false NOT NULL;--> statement-breakpoint
ALTER TABLE "content"."recipe" ADD COLUMN "is_synthetic" boolean DEFAULT false NOT NULL;--> statement-breakpoint
ALTER TABLE "content"."source" ADD COLUMN "is_synthetic" boolean DEFAULT false NOT NULL;--> statement-breakpoint
ALTER TABLE "content"."verification_event" ADD COLUMN "is_automatic" boolean DEFAULT false NOT NULL;--> statement-breakpoint
ALTER TABLE "audit"."publication_event" ADD CONSTRAINT "publication_event_actor_ok" CHECK ("audit"."publication_event"."is_automatic" OR "audit"."publication_event"."performed_by" IS NOT NULL);--> statement-breakpoint
ALTER TABLE "content"."verification_event" ADD CONSTRAINT "verification_event_actor_ok" CHECK (CASE WHEN "content"."verification_event"."is_automatic" THEN "content"."verification_event"."performed_by" IS NULL AND "content"."verification_event"."outcome" = 'revoked' ELSE "content"."verification_event"."performed_by" IS NOT NULL END);