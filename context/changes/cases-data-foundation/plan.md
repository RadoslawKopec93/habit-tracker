# Cases Data Foundation Implementation Plan

## Overview

Create a private, per-user `cases` table with row-level security (RLS) — the minimum schema needed to create and name a case. This is roadmap item **F-01**, the single foundation blocking every other slice in Milestone M-1 (S-01 depends on it directly; everything else depends on S-01 transitively).

## Current State Analysis

- No `supabase/migrations/` directory exists yet — this will be the first migration in the project.
- Supabase auth is fully wired: `src/lib/supabase.ts` creates an SSR client via `@supabase/ssr`, and `src/middleware.ts` resolves `context.locals.user` on every request using `supabase.auth.getUser()`. `auth.uid()` is therefore available to RLS policies once a user is authenticated.
- No domain tables exist (`cases`, tiles, comments) — this migration is the first.
- No `src/types.ts` exists yet — no shared domain types to update in this change (S-01 is the first consumer of `cases` and will introduce them).

## Desired End State

A `cases` table exists in the Supabase schema with RLS enabled, restricting every row to its owning user. A user (via `auth.uid()`) can insert, select, update, and delete only their own rows; no policy permits cross-user access. Verified by running the migration locally and manually confirming isolation between two local Supabase users.

### Key Discoveries:

- `src/lib/supabase.ts:9` — `createServerClient` from `@supabase/ssr`, cookie-based session, already resolves the authenticated user server-side.
- CLAUDE.md mandates: "Always enable RLS on new tables with granular per-operation, per-role policies" and the migration naming format `YYYYMMDDHHmmss_short_description.sql`.
- Roadmap explicitly scopes F-01 to "the minimum schema needed to create and name a case" — case type, schedule, and "done" status are S-01/S-05 concerns, not this foundation's.

## What We're NOT Doing

- Not adding `case_type`, schedule, or `status` columns — those belong to S-01 (case creation) and S-05 (delete/complete), which will add their own migrations.
- Not enforcing the 10-open-case cap (FR-003) — that's application-level logic in S-01, and there's no `status` column yet to distinguish "open" from "done".
- Not adding a `UNIQUE(user_id, name)` constraint — the PRD doesn't require unique case names, and duplicate names are allowed.
- Not writing an automated RLS test/pgTAP script — verified manually against local Supabase for this single-table foundation; no existing DB test harness in the repo to extend.
- Not touching `src/types.ts` or any application code — this change is migration-only.

## Implementation Approach

Single Supabase migration file that creates the `cases` table, an index on `user_id`, enables RLS, and defines four granular per-operation policies for the `authenticated` role. No application code changes are required for this foundation slice.

## Phase 1: Cases table migration

### Overview

Add the `cases` table with RLS to the Supabase schema.

### Changes Required:

#### 1. Migration file

**File**: `supabase/migrations/20260927120000_create_cases_table.sql`

**Intent**: Create the `cases` table scoped to a single owning user, with an index for lookup performance, and RLS policies that make every row invisible and unmodifiable to anyone but its owner.

**Contract**:
- Table `public.cases`:
  - `id uuid primary key default gen_random_uuid()`
  - `user_id uuid not null references auth.users(id) on delete cascade`
  - `name text not null`
  - `created_at timestamptz not null default now()`
- Index: `create index cases_user_id_idx on public.cases (user_id);`
- `alter table public.cases enable row level security;`
- Four policies for role `authenticated`, one per operation (`select`, `insert`, `update`, `delete`), each restricting to `auth.uid() = user_id` (as `using`, and additionally `with check` for `insert`/`update`):

```sql
create policy "cases_select_own" on public.cases
  for select to authenticated
  using (auth.uid() = user_id);

create policy "cases_insert_own" on public.cases
  for insert to authenticated
  with check (auth.uid() = user_id);

create policy "cases_update_own" on public.cases
  for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "cases_delete_own" on public.cases
  for delete to authenticated
  using (auth.uid() = user_id);
```

### Success Criteria:

#### Automated Verification:

- Migration applies cleanly against a fresh local database: `npx supabase db reset`
- `npm run lint` passes (no lint config touches SQL, but confirms no incidental repo breakage)

#### Manual Verification:

- Via Supabase Studio (local, `npx supabase start`) or `psql`, insert a case row as user A and a case row as user B (two distinct `auth.users` rows)
- Querying as user A (with their JWT/session) returns only user A's row; user B's row is not visible
- Attempting to update or delete user B's row while authenticated as user A affects zero rows
- `enable row level security` is confirmed on for `public.cases` (via `\d+ cases` in psql or Studio's table inspector)

**Implementation Note**: After completing this phase and automated verification passes, pause here for manual confirmation from the human that the RLS isolation check was successful before considering the change done.

---

## Testing Strategy

### Manual Testing Steps:

1. Run `npx supabase start` (requires Docker) and `npx supabase db reset` to apply the migration locally.
2. Create two test users via Supabase Studio's Auth panel (or the app's existing sign-up flow at `/auth/signup`).
3. Insert one `cases` row per user directly via SQL (as each user's authenticated role, or via `service_role` with an explicit `user_id`, then verify via each user's session).
4. Confirm cross-user isolation as described in Manual Verification above.

## Migration Notes

Not applicable — this is a net-new table with no existing data to migrate.

## References

- `src/lib/supabase.ts:1-21` — existing Supabase SSR client setup
- `src/middleware.ts:1-25` — existing auth resolution pattern
- `context/foundation/roadmap.md` — F-01 definition (`## Foundations` → `### F-01: Cases data foundation`)
- `context/foundation/prd.md` — Access Control / Guardrails sections

## Progress

> Convention: `- [ ]` pending, `- [x]` done. Append ` — <commit sha>` when a step lands. Do not rename step titles. See `references/progress-format.md`.

### Phase 1: Cases table migration

#### Automated

- [ ] 1.1 Migration applies cleanly against a fresh local database
- [ ] 1.2 `npm run lint` passes

#### Manual

- [ ] 1.3 Cross-user RLS isolation verified (select/update/delete)
- [ ] 1.4 RLS confirmed enabled on `public.cases`
