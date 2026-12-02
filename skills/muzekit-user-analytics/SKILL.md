---
name: muzekit-user-analytics
description: "Report how a Muzekit editor is used: what end users do (active users, sessions, designs created and saved, downloads, per day), one end user's activity, sessions and AI credits, the editor's session and API credit pools for this billing period, and what team members and their connected AI apps changed (audit log, connected apps, API log). Covers the MCP tools and the REST endpoints for the product's own admin pages, nightly jobs and per-user billing. Use when: \"how many people used the editor this week\", \"who are our most active users\", \"how many sessions are left this month\", \"is this user near their AI limit\", \"what did my team change\", \"which AI apps are connected\", \"build a usage dashboard for our admin\"."
license: MIT
metadata:
  author: Muzekit
  version: "1.0.0"
  homepage: https://muzekit.com/docs/api-reference/usage-get
---

# Usage and analytics for a Muzekit editor

Load the `muzekit` skill too. Every number is per environment: report **Live** for real users (pass `environment: "live"`; reading Live needs no **Live changes**), and say which environment a number is from. Reading end users, usage and the logs needs an admin or the owner.

## Pick the question

| Question | MCP tool | REST (the product's server) |
|---|---|---|
| What did end users do, per day? | `get_usage` (`days` 1 to 90, 30 by default) | `GET /v1/usage?days=30` |
| Who are the end users, newest first? Find one | `list_users` (`q`: their id in the product, name or email) | `GET /v1/users?q=…` |
| One end user's last 30 days | `get_user` | `GET /v1/users/{id}` |
| One end user's sessions and AI credits this period | `get_user_usage` | `GET /v1/users/{id}/usage` |
| What one end user made | `list_user_designs` | `GET /v1/templates?user={id}` |
| Latest sessions, who and from where, and the period's session pool | `list_sessions` (`limit` up to 500) | |
| The plan and its limits | `get_editor` | `GET /v1/workspace` (`plan.limits`) |
| This period's sessions and API credits used | `list_sessions` (sessions) | `GET /v1/workspace` (`plan.period`) |
| What members and their AI apps changed | `get_audit_log` (50 a page) | |
| Which AI apps members connected, with what access, last used | `list_connections` | |
| Members and their roles, open invites | `list_team` | |
| API calls and failures in the last 24 hours | `get_request_log` (`errors: true` for failures only) | |

`{id}` takes the `usr_…` id or the product's own id for the user, URL-encoded.

## What the numbers mean

`get_usage` answers a `total` and one row per day (oldest first, zeros on quiet days, `date` in the editor's time zone):

```json
{ "active_users": 412, "sessions": 1380, "templates_created": 96, "templates_saved": 2210, "downloads": 640 }
```

- `active_users`: different end users who did something in the editor.
- `sessions` here counts every time the editor opened. The plan meters fewer: the same user reopening the same template in the same browser within 10 minutes is one session. For the metered number read `plan.period.sessions_used` (`GET /v1/workspace`) or the pool in `list_sessions`.
- Sessions opened from the dashboard are never counted.
- Free localhost sessions in Test have their own monthly cap (`plan.limits.localhost_sessions`).

`get_user_usage` answers `sessions`, `ai_credits_used` and `ai_credits_limit` for the current billing `period`. Past the limit, that user's AI actions are refused with `402 ai_user_limit_reached`; the limit is **AI per user** in the editor's settings in the dashboard. Renders are not counted per user.

## Reports people ask for

- **This week:** `get_usage` with `days: 7` in Live. Give totals, the busiest day, and `downloads / sessions` (how often a session ends in a finished file) and `templates_saved / sessions`.
- **Most active users:** `list_users`, then `get_user` for the top ones by `last_active_at`. Name them by the product's own id and name, which the product sent in sessions.
- **Room left this period:** `plan.period.sessions_used` against `plan.limits.sessions`, and `api_credits_used` against `limits.api_credits` (`null` is unlimited), with `plan.period.end`. Past the session pool, new sessions answer `402 sessions_exhausted` until the next period or more sessions are added in Billing. Don't quote prices or plan names.
- **Team activity:** `get_audit_log` lists each change with who made it; changes an AI app made read as the member "via" the app. Pair it with `list_connections` to show each member's apps, their access and when each was last used. Revoking one (`revoke_connection`) or removing a member (`remove_member`) is a change: confirm first.

## In the product's own admin

Build from the REST endpoints with the Live key, on the server:

```js
const usage = await fetch("https://api.muzekit.com/v1/usage?days=7", {
  headers: { Authorization: `Bearer ${process.env.MUZEKIT_SECRET_KEY}` },
}).then((r) => r.json());
// usage.days: one row a day for a chart; usage.total for the headline numbers
```

- **Nightly job:** after midnight in the editor's `timezone`, ask for `days=2`; the first row is yesterday, complete. Store rows by `date` so a rerun replaces the day.
- **Per-user billing or limits:** read `GET /v1/users/{id}/usage` at the end of each period (`period.end`), or count `session.started` and `template.updated` webhooks, which carry the user's `external_user_id` (`muzekit-renders` shows how to receive them).
- **Warn before a user's AI runs out:** `ai_credits_limit - ai_credits_used`; turn AI features off in that user's next session's `features` if needed (`muzekit-customize`).

Docs: https://muzekit.com/docs/api-reference/usage-get.md, https://muzekit.com/docs/api-reference/users-usage.md, https://muzekit.com/docs/api-reference/workspace-get.md
