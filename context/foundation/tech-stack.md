---
starter_id: 10x-astro-starter
package_manager: npm
project_name: 10xsystemanticity
hints:
  language_family: js
  team_size: solo
  deployment_target: cloudflare-pages
  ci_provider: github-actions
  ci_default_flow: auto-deploy-on-merge
  bootstrapper_confidence: verified
  path_taken: custom
  quality_override: false
  self_check_answers:
    typed: false
    from_official_starter: true
    conventions: false
    docs_current: false
    can_judge_agent: true
  has_auth: true
  has_payments: false
  has_realtime: false
  has_ai: false
  has_background_jobs: false
---

## Why this stack

A solo learner shipping a habit-tracking MVP in 3 weeks (after-hours) with auth
as the only technology-forcing feature. The custom path was walked because no
vetted default exists for a split TypeScript-frontend + Java-backend stack;
after weighing a Vue+Spring split (two deployable pieces — a static SPA plus a
long-running JVM server to operate) against a single-ecosystem alternative, the
10x Astro Starter was chosen to avoid managing a standalone backend service.
It is also the verified recommended default for `(web-app, js)`, clears all
four agent-friendly gates, and bundles Supabase (Postgres + auth) so FR-001/
FR-002/FR-013 (account, login, password reset) are covered out of the box.
Deployment is Cloudflare Pages/Workers — the starter's default, serverless, no
server instance to manage. CI runs on GitHub Actions with auto-deploy-on-merge.
The self-check flagged some friction (typed/conventions/docs-current marked
not-true by the user), but the user's confidence in judging agent output held,
and the switch to this verified default already resolves most of that risk.
