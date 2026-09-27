---
project: "10xsysteMANticity"
version: 1
status: draft
created: 2026-09-17
context_type: greenfield
product_type: web-app
target_scale:
  users: medium
  qps: low
  data_volume: small
timeline_budget:
  mvp_weeks: 3
  hard_deadline: null
  after_hours_only: true
---

## Vision & Problem Statement

Staying systematic about a personal habit is hard whether the goal is to *do* something consistently (e.g. run on a schedule) or to *avoid* something (e.g. not smoke). Without a visible, low-friction way to track progress and get small gratification for each day held, people lose track of streaks and slip silently — missing two days without noticing until the habit has already broken.

Most habit trackers impose a fixed cadence (daily, or a fixed weekly pattern). This app's insight is that habit schedules aren't uniform: a user should be able to define, per case, which days in a given month actually count (e.g. "odd-numbered days in May" for a running case), and the app tracks and nudges against that custom schedule rather than a generic one.

## User & Persona

**Primary persona:** Anyone trying to build or break a personal habit — a self-directed individual managing their own "cases" (pursuit habits like running, or avoidance habits like not smoking). They reach for the app once daily, at the end of the day, to check in and mark that day's tile(s) done or not-done across their active cases.

## Success Criteria

### Primary
- A user can sign up (email + password, no confirmation email), log in, create both an avoidance case ("No smoking") and a pursuit case ("running") with custom scheduled days, mark past tiles done/not-done via hover, and add a comment to a tile — the full loop from account creation to a marked, commented tile works end to end.

### Secondary
- A user can review a past month's calendar for a case and see the overall pattern (e.g. "didn't smoke all of May except one day").

### Guardrails
- Data privacy: one user's cases, calendars, and comments are never visible to another user. Given that case-sharing via invitation is planned for a future version, v1 must default every case to fully private.

## User Stories

### US-01: User marks yesterday's avoidance-case tile and adds a comment

- **Given** a logged-in user with a "No smoking" case, where yesterday's tile is orange (unmarked)
- **When** they hover the tile, choose red ("I smoked"), then double click the tile and add a comment
- **Then** the tile turns red, the marking is saved, and the comment is attached to that tile

#### Acceptance Criteria
- Hovering (desktop) or tapping (touch) an unmarked or already-marked tile reveals both red and green options
- Selecting a color persists immediately (no separate save step)
- A tile can carry at most one comment at a time; adding a new comment replaces the prior one unless stated otherwise
- Re-marking a previously marked tile (FR-011) is allowed within 48 hours of its original marking and updates its color immediately; past that window the tile locks
- A future day not yet due is shown gray, not orange; orange is reserved for a past day that was never marked

### US-02: User is informed of a missed pursuit-case routine on login

- **Given** a logged-in user with a "running" case whose scheduled days include two consecutive missed sessions since their last login
- **When** they log in
- **Then** a summary banner/list shows the case name and how many sessions/days were missed, without blocking access to the rest of the app

#### Acceptance Criteria
- The check only counts a case once it has 2 or more consecutive missed scheduled days/sessions — a single miss does not trigger the summary
- The summary lists every case currently meeting the 2-miss threshold, not just one
- Dismissing or ignoring the summary does not block navigation into the app

## Functional Requirements

### Account & Access
- FR-001: User can create an account with email and password. Priority: must-have
  > Socratic: No counter-argument; stands as written.
- FR-002: User can log in with email and password. Priority: must-have
  > Socratic: Counter-argument considered: "login without a 'forgot password' flow creates a dead end for locked-out users." Resolution: accepted — added FR-013 (password reset via email link) to v1 scope.
- FR-013: User can reset a forgotten password via an emailed reset link. Priority: must-have

### Case management
- FR-003: User can create a "case" and name it, up to a cap of 10 open cases. Priority: must-have
  > Socratic: Counter-argument considered: "no cap on case count could clutter the UI and slow the daily check-in ritual." Resolution: added a soft cap of 10 open cases; cases marked "done" (FR-012) don't count against it, so finishing a habit never forces a choice between the cap and losing history.
- FR-004: User can choose a case type — avoidance (runs daily by default) or pursuit (custom scheduled days). Priority: must-have
  > Socratic: No counter-argument; stands as written.
- FR-005: For a pursuit case, user can pick specific scheduled days via a graphical calendar, limited to the current month and next month. Priority: must-have
  > Socratic: Counter-argument considered: "unlimited future-month scheduling adds calendar-UI complexity most users won't use in an MVP." Resolution: scoped the picker to current + next month only, covering the original running-schedule example without open-ended range.
- FR-010: User can delete a case, permanently removing it and its history. Priority: must-have
  > Socratic: No counter-argument; stands as written. Permanent deletion remains distinct from the "done" status (FR-012), which preserves history.
- FR-012: User can mark a case as "done" (distinct from deleting it) — a done case keeps its full history but no longer expects daily/scheduled check-ins and doesn't count against the open-case cap. Priority: must-have

### Tile tracking
- FR-006: User can view a case's calendar of tiles, color-coded by state (green = done, red = not-done, orange = missed/overdue past day, gray = future day not yet due). Priority: must-have
  > Socratic: Counter-argument considered: "using the same orange for a future day and an actually-missed past day is confusing — future isn't 'overdue' yet." Resolution: added a 4th neutral state (gray) for future/not-yet-due days; orange is reserved for genuinely missed past days.
- FR-007: User can mark a tile's done/not-done state via hover (desktop) or tap (touch devices). Priority: must-have
  > Socratic: Counter-argument considered: "hover-only interaction has no equivalent on touch devices, and this web app will likely be used on mobile browsers." Resolution: added tap-to-reveal as the touch equivalent of hover.
- FR-008: User can double click a tile to add a comment explaining that day. Priority: must-have
  > Socratic: Counter-argument considered: "comments may see little real use, adding a storage/UI subsystem for marginal value." Resolution: kept must-have — comments support the "why did I slip" reflection that differentiates this from a plain tracker.
- FR-011: User can change a tile's marking within 48 hours of when it was originally set. Priority: must-have
  > Socratic: Counter-argument considered: "unrestricted retroactive edits let a user freely rewrite red tiles to green, undermining honest self-tracking." Resolution: restricted edits to a 48-hour window after the original marking; older tiles lock.

### Review
- FR-009: User can review a past month's calendar for a case to see the overall pattern. Priority: nice-to-have
  > Socratic: Counter-argument considered: "this may be redundant with FR-006's calendar view if month navigation is implicit there." Resolution: kept as a distinct FR — it represents an explicit review capability, not just incidental navigation.

### Reminders
- FR-014: On login, user sees a summary banner/list of any case(s) with 2+ consecutive missed days/sessions since their last check-in. Priority: must-have

## Non-Functional Requirements

- Marking a tile, viewing a case's calendar, and loading the login missed-routine summary all feel instant to the user — perceived response under ~1 second for each action.
- The product is usable on the latest versions of mainstream desktop and mobile browsers (both touch and hover input are supported).
- When a user deletes a case (FR-010), its data (tiles, comments, schedule) is actually removed, not merely hidden from view.

## Business Logic

The app tracks each case against its own defined schedule (daily for avoidance cases, user-picked days for pursuit cases) and, on login, surfaces any case where the user has missed 2 or more consecutive scheduled check-ins since they last logged in.

The rule consumes two user-facing inputs: the case's schedule (which days count) and the user's actual marking history for those days (marked done, marked not-done, or left unmarked). Its output is a per-case "missed" flag once the 2-consecutive-miss threshold is crossed. The user encounters this as a login-time summary banner/list (FR-014), separate from the passive color-coding already visible on the calendar itself (FR-006).

## Access Control

Login-based accounts (email + password, or OAuth) — each user's cases, calendars, and history are private to them.

Two roles are defined for future extensibility: `admin` and `guest`. In the MVP, both roles have identical rights (every user manages only their own cases; no admin-only capability is exercised yet).

## Non-Goals

- **No case sharing / multi-user cases.** Every case is single-owner and private in v1; invitation-based sharing is a deliberate future idea but explicitly excluded now.
- **No native mobile app.** Web-only for v1; no iOS/Android app.
- **No third-party integrations.** No calendar sync, fitness-tracker integration, or similar external platform connections.
- **No offline support.** The app requires a live connection; no offline-first guarantee.

## Open Questions

None — the shaping session's quality cross-check passed with no gaps identified. All required fields and sections were fully specified during shaping.
