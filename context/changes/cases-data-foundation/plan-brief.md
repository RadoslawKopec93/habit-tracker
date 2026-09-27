# Cases Data Foundation — Plan Brief

> Full plan: `context/changes/cases-data-foundation/plan.md`

## What & Why

Create a private, per-user `cases` table with row-level security (RLS) — the minimum schema needed to create and name a case. This is roadmap item F-01, the single foundation that blocks every other slice in Milestone M-1 (S-01 depends on it directly; everything else depends on S-01 transitively).

## Starting Point

No `supabase/migrations/` directory exists yet — this is the first migration in the project. Supabase auth is already fully wired (`src/lib/supabase.ts`, `src/middleware.ts`), so `auth.uid()` is available for RLS policies as soon as this table exists.

## Desired End State

A `cases` table exists with RLS enabled such that a user can only ever see, insert, update, or delete their own rows — never another user's. This directly satisfies the PRD's Access Control Guardrail before any real case data exists.

## Key Decisions Made

| Decision | Choice | Why (1 sentence) |
| --- | --- | --- |
| Column scope | Strictly minimal: `id`, `user_id`, `name`, `created_at` | Matches the roadmap's own scoping of F-01 (create + name only); type/schedule/status are S-01/S-05's job. |
| Case name uniqueness | No uniqueness constraint | PRD is silent on this; avoids an insert-failure mode S-01 would otherwise have to handle. |
| RLS policy model | 4 granular per-operation policies for role `authenticated` | Matches CLAUDE.md's explicit convention and the PRD's strict privacy guardrail. |
| Verification approach | Manual check via local Supabase | No existing DB test harness in the repo; automated pgTAP would be new tooling for a single-table foundation. |

## Scope

**In scope:** one Supabase migration creating `public.cases` (id, user_id, name, created_at), an index on `user_id`, RLS enabled, and 4 per-operation policies restricting access to `auth.uid() = user_id`.

**Out of scope:** case type/schedule columns, "done" status, the 10-open-case cap, unique name constraint, automated RLS tests, any application code (`src/types.ts`, API routes, UI).

## Architecture / Approach

Single SQL migration file, no application code changes. `auth.users` is the existing Supabase auth table; `cases.user_id` references it with `on delete cascade`.

## Phases at a Glance

| Phase | What it delivers | Key risk |
| --- | --- | --- |
| 1. Cases table migration | `public.cases` table + index + RLS policies | Getting RLS wrong here is costly to retrofit once real case data exists — verify isolation manually before moving on. |

**Prerequisites:** Local Supabase running (`npx supabase start`, requires Docker).
**Estimated effort:** Single session, one migration file.

## Open Risks & Assumptions

- Assumes `auth.users` already exists in the local/remote Supabase project (standard Supabase Auth schema) — not something this migration creates.
- No automated regression test for RLS isolation; a future change to this table's policies won't be caught by CI, only by manual re-verification.

## Success Criteria (Summary)

- Migration applies cleanly to a fresh local database.
- A user's `cases` rows are invisible and unmodifiable to every other user, verified manually against two local Supabase users.
