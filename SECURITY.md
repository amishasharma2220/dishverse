# Security

## Reporting a vulnerability

Please do not open a public issue for a security problem. Use GitHub's private vulnerability reporting for this repository (the "Report a vulnerability" button under the Security tab). If that option is not available, open an issue that says only that you have a security report and ask for a private channel, without any details.

Please include what you found, how to reproduce it, and what it could expose.

## Scope

There is no deployed application yet. Reports are most useful about:

- credentials, keys or personal data accidentally committed to this repository;
- copyrighted or restricted material that should not be public.

## How secrets are handled

- Database connection strings and API keys live only in environment variables: locally in `.env.local` (ignored by Git) and in the hosting provider's environment settings.
- The planned design has the public website connect with a read-only database role that can see published content only.
- If a secret is ever committed, it is treated as exposed: it is revoked and replaced, not just deleted from the history.
