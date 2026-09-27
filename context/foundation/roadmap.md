---
project: "10xsysteMANticity"
version: 1
status: draft
created: 2026-09-25
updated: 2026-09-27
prd_version: 1
main_goal: low-complexity
top_blocker: time
milestone_id: first-habit-loop
milestone_seq: 1
milestone_status: open
---

# Roadmap: 10xsysteMANticity

> Derived from `context/foundation/prd.md` (v1) + auto-researched codebase baseline.
> Edit-in-place; archive when superseded.
> Slices below are listed in dependency order. The "At a glance" table is the index.

## Milestone

**M-1: First complete habit-tracking loop** — Status: open

- **Intent:** Ship the smallest full habit-tracking loop — from creating a case through marking and commenting on a tile — while account recovery and case lifecycle management run on a parallel, lower-priority track, sized to a solo, after-hours, 3-week budget.
- **Source materials:** `context/foundation/prd.md` (v1)
- **Done when:** every F-NN and S-NN below is `done`.
- **Scope anchors:** FR-003 through FR-014 (case management, tile tracking, review, reminders, password reset) and US-01, US-02. FR-001/FR-002 (account creation, login) are out of scope for this milestone — see `## Baseline`.

## Vision recap

Staying systematic about a personal habit is hard: without a visible, low-friction way to track progress, people lose a streak silently before they notice it's broken. This app's core insight — its wedge (the one trait that, if removed, makes it indistinguishable from a generic habit tracker) — is that a habit's schedule isn't uniform: a user defines, per case, which days in a month actually count, rather than being forced into a fixed daily or weekly cadence.

## North star

**S-02: Create a case, view its calendar, mark a tile, and add a comment** — the smallest end-to-end flow that proves the core loop works, sequenced as early as its one prerequisite (S-01) allows.

> "North star" here means the smallest end-to-end slice whose successful delivery proves the app's core hypothesis — placed early because everything else only matters if this works. S-02 tracks the PRD's Primary Success Criterion almost verbatim: create a case, mark a tile done/not-done via hover, and add a comment to it.

## At a glance

| ID   | Change ID                    | Outcome (user can …)                                                              | Prerequisites | PRD refs                    | Status   |
| ---- | ----------------------------- | ----------------------------------------------------------------------------------- | -------------- | ---------------------------- | -------- |
| F-01 | cases-data-foundation          | (foundation) private, per-user `cases` table with RLS exists                        | —              | Access Control, Guardrails   | planning |
| S-01 | create-case-with-schedule      | create a case (avoidance or pursuit), naming it and picking scheduled days          | F-01           | FR-003, FR-004, FR-005       | proposed |
| S-02 | mark-tile-with-comment         | view a case's tile calendar, mark a tile (hover/tap, editable within 48h), comment  | S-01           | FR-006, FR-007, FR-008, FR-011, US-01 | proposed |
| S-05 | delete-or-complete-case        | permanently delete a case, or mark it done instead                                  | S-01           | FR-010, FR-012               | proposed |
| S-06 | password-reset-via-email       | reset a forgotten password via an emailed link                                      | —              | FR-013                       | ready    |
| S-03 | missed-routine-login-summary   | see a login-time summary of any case(s) with 2+ consecutive missed days             | S-01, S-02     | FR-014, US-02                | proposed |
| S-04 | review-past-month-calendar     | review a past month's calendar for a case                                           | S-02           | FR-009                       | proposed |

## Streams

Navigation aid — groups items that share a Prerequisites chain. Canonical ordering still lives in the dependency graph below; this table is the proposed reading order across parallel tracks.

| Stream | Theme                  | Chain                                     | Note                                                                                   |
| ------ | ----------------------- | ------------------------------------------ | --------------------------------------------------------------------------------------- |
| A      | Case & tile core loop   | `F-01` → `S-01` → `S-02` → `S-03` → `S-04` | Carries the north star (`S-02`) and the must-have domain rule through to the nice-to-have review slice. |
| B      | Case lifecycle          | `S-05`                                    | Depends on `S-01` (Stream A); small and independent of tile mechanics — a quick win once cases exist. |
| C      | Account recovery        | `S-06`                                    | Fully independent of the case/tile domain; ready from day one, in parallel with everything else. |

## Baseline

What's already in place in the codebase as of `2026-09-25` (auto-researched + user-confirmed).
Foundations below assume these are present and do NOT re-scaffold them.

- **Frontend:** present — Astro 7 SSR + React islands, Tailwind, shadcn/ui (`src/layouts/Layout.astro`, `src/pages/index.astro`, `src/components/ui/`).
- **Backend / API:** partial — only auth API routes exist (`src/pages/api/auth/{signin,signup,signout}.ts`); no domain routes (cases/tiles/comments) yet.
- **Data:** absent — no `supabase/migrations` directory, no schema for cases/tiles/comments (Supabase client is wired via `src/lib/supabase.ts`, but no domain tables).
- **Auth:** partial — sign-up/sign-in/sign-out + session middleware present (`src/middleware.ts`, `src/pages/auth/{signin,signup,confirm-email}.astro`), which already delivers **FR-001** and **FR-002** in full — neither appears as a roadmap item. Only the password-reset flow (**FR-013**) is missing, tracked as `S-06`.
- **Deploy / infra:** per `tech-stack.md` — Cloudflare Workers/Pages (`wrangler.jsonc` present), GitHub Actions CI with auto-deploy-on-merge.
- **Observability:** absent — no Sentry/Datadog/OTel/logging library found; not required by any PRD FR or NFR, so no foundation is proposed for it.

## Foundations

### F-01: Cases data foundation

- **Outcome:** (foundation) a private, per-user `cases` table exists with row-level security limiting every row to its owner — the minimum schema needed to create and name a case.
- **Change ID:** cases-data-foundation
- **PRD refs:** Access Control ("each user's cases, calendars, and history are private to them"), Guardrails ("one user's cases, calendars, and comments are never visible to another user")
- **Unlocks:** S-01 directly; every other slice depends on S-01 transitively, so this is the single blocking foundation for the whole milestone.
- **Prerequisites:** — (Supabase client already wired per Baseline)
- **Parallel with:** S-06
- **Blockers:** —
- **Unknowns:** —
- **Risk:** Getting per-user RLS right before any real case data exists is safer than retrofitting a privacy policy onto live rows later — the PRD's explicit privacy Guardrail makes this the one piece of Data worth investing in deeply, per the interview.
- **Status:** planning

## Slices

### S-01: Create a case with a custom schedule

- **Outcome:** user can create a case, name it (up to a cap of 10 open cases), choose its type (avoidance — daily by default — or pursuit), and for a pursuit case pick specific scheduled days via a calendar limited to the current and next month.
- **Change ID:** create-case-with-schedule
- **PRD refs:** FR-003, FR-004, FR-005
- **Prerequisites:** F-01
- **Parallel with:** S-06
- **Blockers:** —
- **Unknowns:** —
- **Risk:** Establishes the case shape (type, cap enforcement, schedule) every later slice reads — worth getting the avoidance/pursuit distinction right here since S-02 and S-03 both depend on it.
- **Status:** proposed

### S-02: Mark a tile and add a comment

- **Outcome:** user can view a case's calendar of tiles (green/red/orange/gray color-coded), mark a tile done/not-done via hover (desktop) or tap (touch), change that marking within 48 hours of when it was set, and add a comment to a tile via double click (one comment per tile, new replaces old).
- **Change ID:** mark-tile-with-comment
- **PRD refs:** FR-006, FR-007, FR-008, FR-011, US-01
- **Prerequisites:** S-01
- **Parallel with:** S-05, S-06
- **Blockers:** —
- **Unknowns:** —
- **Risk:** Bundles the tiles/comments schema with the marking interaction and the 48h edit-lock rule in one slice — sequenced as the north star because it's the smallest flow that proves the app's daily-use loop end to end, and the PRD leaves no open question against it.
- **Status:** proposed

### S-05: Delete or complete a case

- **Outcome:** user can permanently delete a case (removing its tiles, comments, and schedule), or, as a distinct action, mark a case as done — a done case keeps its full history and no longer counts against the 10-open-case cap.
- **Change ID:** delete-or-complete-case
- **PRD refs:** FR-010, FR-012
- **Prerequisites:** S-01
- **Parallel with:** S-02, S-03, S-04, S-06
- **Blockers:** —
- **Unknowns:** —
- **Risk:** Independent of the tile/comment mechanics — deletion only needs to cascade whatever child data exists at the time it ships (tiles/comments added by S-02 inherit the same cascade automatically), so this can be built and shipped without waiting on S-02.
- **Status:** proposed

### S-06: Reset a forgotten password

- **Outcome:** user who forgot their password can request a reset link by email and set a new password.
- **Change ID:** password-reset-via-email
- **PRD refs:** FR-013
- **Prerequisites:** —
- **Parallel with:** F-01, S-01, S-02, S-03, S-04, S-05
- **Blockers:** —
- **Unknowns:** —
- **Risk:** Fully independent of the case/tile domain and of the existing sign-up/sign-in scaffold it extends — safe to build anytime; it's sequenced without urgency only because it isn't on the path to the north star, not because it's harder.
- **Status:** ready

### S-03: Missed-routine login summary

- **Outcome:** user sees a login-time summary banner/list naming every case with 2 or more consecutive missed scheduled days since their last login, without it blocking access to the rest of the app.
- **Change ID:** missed-routine-login-summary
- **PRD refs:** FR-014, US-02
- **Prerequisites:** S-01, S-02
- **Parallel with:** S-04, S-05, S-06
- **Blockers:** —
- **Unknowns:** —
- **Risk:** The 2-consecutive-miss rule needs a real case schedule (S-01) and real marking history (S-02) to compute against — sequencing it after both avoids building and testing the domain rule against fabricated data.
- **Status:** proposed

### S-04: Review a past month's calendar

- **Outcome:** user can navigate to and view a past month's tile calendar for a case, seeing the overall pattern for that month.
- **Change ID:** review-past-month-calendar
- **PRD refs:** FR-009
- **Prerequisites:** S-02
- **Parallel with:** S-03, S-05, S-06
- **Blockers:** —
- **Unknowns:** —
- **Risk:** Nice-to-have per PRD priority — sequenced after the must-have loop (S-01–S-03) so the low-complexity goal isn't compromised by early investment in a non-must-have feature.
- **Status:** proposed

## Backlog Handoff

| Roadmap ID | Change ID                  | Suggested issue title                                  | Ready for `/10x-plan` | Notes                                    |
| ---------- | ---------------------------- | -------------------------------------------------------- | ---------------------- | ------------------------------------------ |
| F-01       | cases-data-foundation         | Cases table with per-user RLS                             | yes                     | —                                           |
| S-01       | create-case-with-schedule     | Create case (avoidance/pursuit) with custom schedule      | no                      | Blocked on F-01                             |
| S-02       | mark-tile-with-comment        | Mark tile (hover/tap, 48h edit) and add a comment         | no                      | Blocked on S-01; north star                 |
| S-05       | delete-or-complete-case       | Delete a case or mark it done                              | no                      | Blocked on S-01                             |
| S-06       | password-reset-via-email      | Password reset via emailed link                            | yes                     | —                                           |
| S-03       | missed-routine-login-summary  | Login summary for 2+ consecutive missed days               | no                      | Blocked on S-01, S-02                       |
| S-04       | review-past-month-calendar    | Review a past month's calendar                              | no                      | Blocked on S-02; nice-to-have (FR-009)      |

This table is the clean handoff to Jira/Linear or any MCP-backed backlog. Include one row for every `F-NN` and `S-NN`. It should be compact enough to copy into issues, but it must not duplicate the detailed roadmap body.

## Open Roadmap Questions

None. The PRD's `## Open Questions` section is empty, and the anchor interview (main goal, north star, top blocker) raised no additional cross-slice questions requiring resolution before planning.

## Parked

- **Case sharing between users via invitation.** Why parked: PRD §Non-Goals — "No case sharing / multi-user cases... invitation-based sharing is a deliberate future idea but explicitly excluded now."
- **Native mobile app.** Why parked: PRD §Non-Goals — "No native mobile app. Web-only for v1."
- **Third-party integrations (calendar sync, fitness trackers, etc.).** Why parked: PRD §Non-Goals — "No third-party integrations."
- **Offline support.** Why parked: PRD §Non-Goals — "No offline support. The app requires a live connection."

## Milestone History

(empty — first milestone)

## Done

(empty — nothing archived yet)
