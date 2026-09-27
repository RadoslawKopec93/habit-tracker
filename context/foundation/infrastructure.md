---
project: "10xsysteMANticity"
researched_at: 2026-09-22
recommended_platform: Cloudflare Workers/Pages
runner_up: Render
context_type: mvp
tech_stack:
  language: javascript/typescript
  framework: astro
  runtime: cloudflare-workers
---

## Recommendation

**Deploy on Cloudflare Workers/Pages.**

The project already targets this platform — the `@astrojs/cloudflare` adapter and `wrangler.jsonc` are already scaffolded, so this is a zero-switching-cost choice, not a new integration. It scored a clean Pass on all five agent-friendly criteria (CLI-first via `wrangler`, fully managed/serverless, extensive agent-readable docs via `llms.txt`, deterministic version-based deploy/rollback, and MCP/agent integration support), comfortably fits the free tier at the project's expected 10k–100k monthly requests, and matches the interview constraints: no persistent-connection requirement (Q1: No), single-region traffic is sufficient (Q4), and Supabase remains an external, independent data provider (Q5) — Cloudflare's own managed services (D1/KV/R2) are not needed and weren't used to inflate the score.

## Platform Comparison

Hard filters applied: none eliminated a candidate — the project does not require persistent connections/WebSockets (interview Q1: No), and all six platforms support JS/TS/Astro SSR via an official or community adapter, so no runtime-incompatibility filter applied. Soft weights from the interview (Q2 no strong cost/DX preference, Q3 no prior platform familiarity, Q4 single region sufficient, Q5 external data provider already chosen) did not favor any platform strongly enough to override the raw criteria scores.

| Platform | CLI-first | Managed/Serverless | Agent-readable docs | Stable deploy API | MCP / Integration | Weighted score |
|---|---|---|---|---|---|---|
| **Cloudflare Workers** | Pass | Pass | Pass | Pass | Pass | **24** |
| Vercel | Pass | Pass | Partial | Pass | Partial (beta) | 21 |
| Render | Partial | Pass | Pass | Pass | Pass (GA) | 21 |
| Netlify | Partial | Pass | Pass | Partial | Pass | 18 |
| Railway | Partial | Pass | Pass | Partial | Pass (beta-adjacent) | 18 |
| Fly.io | Partial | Pass | Partial | Partial | Pass | 16 |

Weights: CLI-first / Managed / Stable deploy API = heavy; Agent-readable docs = medium; MCP/Integration = light (per `references/agent-friendly-criteria.md` default guidance — no interview answer justified deviating from these defaults).

**Notes per platform:**
- **Cloudflare**: `wrangler deploy`/`wrangler rollback`/`wrangler tail` cover the full operational loop; docs are fetchable as raw markdown (`llms.txt`/`llms-full.txt` at multiple scopes); free plan covers 100k req/day, well above this project's expected volume.
- **Vercel**: Official `@astrojs/vercel` adapter and strong CLI (`vercel deploy`/`rollback`/`logs`), but docs live inside a large monorepo with no clean public markdown source (Partial), and both WebSocket support and the Vercel MCP server are in Public Beta as of the research date.
- **Render**: CLI covers deploy/rollback/logs, but the platform is dashboard/Blueprint(`render.yaml`)-first with CLI as a secondary layer (Partial on CLI-first); MCP server is GA (unlike Vercel's beta) and docs have a dedicated "Copy page as markdown" + `llms.txt`.
- **Netlify**: Docs and MCP are both strong (GA MCP server with a dedicated Claude Code setup guide), but there is no CLI-native rollback command — reverting to a prior deploy requires the dashboard or API.
- **Railway**: Strong docs and MCP (hosted MCP server + official Claude Code plugin), but CLI can only redeploy/restart the *latest* deployment — rolling back to an arbitrary older one is dashboard-only.
- **Fly.io**: Genuinely strong for persistent processes/WebSockets (not needed here) and has agent tooling (`flymcp`, Sprites), but requires a full adapter swap to `@astrojs/node` plus a Dockerfile, has no CLI-native rollback command, and its historical free tier was removed for new accounts in 2024 (real cost from day one).

### Shortlisted Platforms

#### 1. Cloudflare Workers/Pages (Recommended)

Already the project's scaffolded target (adapter + `wrangler.jsonc` in place) — the only shortlisted platform requiring zero migration work. Full Pass across all five criteria, comfortably free at this traffic level, and its `nodejs_compat` / `astro:env` quirks are known and documented rather than novel unknowns.

#### 2. Render

Would require swapping to `@astrojs/node` and paying for the $7/mo Starter tier to avoid the 15-minute free-tier spin-down (1-minute cold start), but offers a fully CLI-scriptable deploy+rollback loop and a GA (not beta) MCP server — the strongest alternative if Cloudflare's Workers-specific quirks (`nodejs_compat`, open `astro:env` issues) become a real blocker.

#### 3. Vercel

Has the most Astro-native tooling of the alternatives (official `@astrojs/vercel` adapter, mature CLI), but its docs aren't cleanly agent-readable and both WebSocket support and its MCP server are still in Public Beta — a reasonable second-alternative but currently less mature for agent-driven operations than Render.

## Anti-Bias Cross-Check: Cloudflare Workers/Pages

### Devil's Advocate — Weaknesses

1. Cloudflare is actively steering new projects from classic Pages toward "Workers + static assets" — even though the project already targets the Workers-based adapter, any future Cloudflare strategy shift could still force unplanned `wrangler.jsonc`/config migration.
2. The `nodejs_compat` compatibility flag is *required*, not optional, for SSR that touches Node APIs — a silent build failure risk if a future dependency assumes a fuller Node environment without that flag being (re-)verified.
3. Open, Cloudflare-specific bugs exist around `astro:env`/secrets access (e.g. inside GitHub Actions) — a real risk that environment variables, including Supabase keys, don't behave as expected in every execution path.
4. Workers is a request-scoped isolate model — any future need for a long-running background process (e.g. a scheduled reminder job for missed habit check-ins) requires learning Durable Objects/Cron Triggers rather than extending the current request/response model directly.
5. Cloudflare's agentic/MCP tooling (remote MCP server hosting) is a newer (2025) product surface — less battle-tested than, for example, Render's GA MCP server, despite Cloudflare's docs presenting it as production-ready.

### Pre-Mortem — How This Could Fail

Six months after deploying on Cloudflare Workers, the solo developer finds the choice was a mistake. Early on, `nodejs_compat` worked fine locally, but after a routine `@supabase/ssr` dependency bump, the production build started silently failing over a missing Node polyfill — an evening lost diagnosing the gap between `wrangler dev` and real Workers behavior. In parallel, Cloudflare announced another step in winding down classic Pages, forcing a `wrangler.jsonc` update and a re-test of the deploy pipeline right before an important demo. Being unfamiliar with the platform (interview answer: "no strong familiarity"), the developer had no intuition for where to find diagnostics — `wrangler tail` worked, but sessions cut off after roughly 60 seconds, hampering debugging of longer request sequences. None of these problems was individually unsolvable, but each cost time the 3-week after-hours MVP timeline didn't have, and the assumed "zero switching cost" (because the project already used Cloudflare) turned out to be illusory — the platform's learning curve simply moved from adapter selection to production debugging.

### Unknown Unknowns

- `wrangler rollback` only reverts Worker *code* — if D1/KV/Queues bindings are added later, rollback will not revert their state/data, which can leave code and data inconsistent after an emergency rollback.
- `wrangler tail` (live log streaming) has a session time limit (~60 seconds before forced termination) — not obvious from marketing docs, and can surprise a developer mid-debug on a longer-running production issue.
- Cloudflare's strategic direction ("Pages → Workers + static assets") means new platform features (Secrets Store, Workflows, Containers) ship Workers-only — if any part of the current setup unknowingly still relies on older Pages-specific mechanics, it could be left behind by future platform improvements.
- The free plan's request quota (100k/day) is metered per Cloudflare *account*, not per project — if another Workers project is later added to the same account, the limits are shared, which isn't obvious from the pricing page alone.
- The free plan caps CPU time per invocation (10ms) — sufficient for a simple habit tracker today, but if the "2+ consecutive missed check-ins" rule (FR-014) grows more complex or processes larger datasets per request, this limit could be hit without an obvious error message.

## Operational Story

- **Preview deploys**: `wrangler versions upload` creates a preview version with its own URL without shifting production traffic; `wrangler versions deploy` promotes a version to serve production traffic. No special protection is configured by default — treat preview URLs as accessible unless Cloudflare Access is added later.
- **Secrets**: `SUPABASE_URL`/`SUPABASE_KEY` are declared as server-only secrets via Astro's `astro:env` schema and set as Worker secrets (`wrangler secret put`) for production, or in `.dev.vars` (gitignored) for local dev. Only accounts with dashboard/API access to the Cloudflare account can read configured secrets; rotate by re-running `wrangler secret put` with the new value.
- **Rollback**: `wrangler rollback [<version-id>]` instantly reactivates a prior Worker version across routes/domains — fast, but reverts code only, not any bound data resources (not currently used by this project, since Supabase is external).
- **Approval**: Promoting a new version to production traffic and rotating the Supabase service keys should require human approval; routine `wrangler deploy`/`versions upload` to a preview version can be done unattended by an agent.
- **Logs**: `wrangler tail` streams live production logs from the terminal (session auto-terminates after ~60s and must be restarted for continued tailing); no separate MCP-based log tool confirmed in this research pass — CLI is the primary read path today.

## Risk Register

| Risk | Source | Likelihood | Impact | Mitigation |
|---|---|---|---|---|
| Silent SSR build failure after a dependency bump touches a Node API without `nodejs_compat` coverage | Pre-mortem | M | M | Pin dependency versions for Supabase client libs; run `npm run build` + `wrangler dev` locally before every deploy that touches dependencies, not just `npm run dev` |
| `astro:env`/secrets access behaves unexpectedly in some execution paths (e.g. CI) | Devil's advocate | M | H | Smoke-test (`npm run smoke`) against a deployed preview version after any env/secrets change, not just locally |
| Emergency `wrangler rollback` reverts code but not bound resource state if D1/KV/Queues are adopted later | Unknown unknowns | L | M | If any Cloudflare-managed data resource is added in the future, document its own rollback/migration procedure separately from code rollback |
| `wrangler tail` session cuts off (~60s) during a longer production debugging session | Unknown unknowns | M | L | Re-run `wrangler tail` in a loop, or pipe to a file with `--format json` for a persistent record during an incident |
| Cloudflare's Pages→Workers strategic shift requires unplanned config migration | Devil's advocate | L | M | Periodically check the Workers/Pages changelog; since the project already uses the Workers-based adapter (not classic Pages Functions), exposure is already minimized |
| Free-plan CPU-per-invocation limit (10ms) hit if the missed-check-in rule (FR-014) grows more complex | Unknown unknowns | L | M | Keep the missed-check-in computation lightweight (bounded per-case lookback window); monitor for CPU-limit errors in `wrangler tail` output post-launch |
| Free-plan request quota (100k/day) is account-wide, not per-project | Unknown unknowns | L | L | Confirm no other Workers project shares this Cloudflare account before relying on the free tier long-term |

## Getting Started

1. Confirm the existing adapter is current: `@astrojs/cloudflare` is already installed and `wrangler.jsonc` already exists in the repo (no new adapter install needed).
2. Authenticate: `npx wrangler login`.
3. Set production secrets: `npx wrangler secret put SUPABASE_URL` and `npx wrangler secret put SUPABASE_KEY` (values from the Supabase dashboard, per `README.md`'s Supabase Configuration section).
4. Build and deploy: `npm run build` then `npx wrangler deploy` (or `npx wrangler versions upload` for a non-production preview first).
5. Verify: run `npm run smoke` with `BASE_URL` pointed at the deployed URL to confirm the auth flow works end-to-end in production.

## Out of Scope

The following were not evaluated in this research:
- Docker image configuration
- CI/CD pipeline setup (the project's existing GitHub Actions workflow is unaffected by this decision)
- Production-scale architecture (multi-region, HA, DR)
