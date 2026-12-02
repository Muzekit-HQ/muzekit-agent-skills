---
name: muzekit
description: "Muzekit is a white-label image and video editor that a SaaS product embeds for its own users, plus an API that renders the same templates. Covers how the pieces fit (editors, Test and Live, sessions, end users, templates and keys), connecting the hosted MCP server with OAuth, the REST API, the rules for secret keys, reading MCP results and the errors you meet first. Use when: \"what is Muzekit\", \"connect Muzekit to Claude\", \"call the Muzekit API\", \"why does the editor say origin_not_allowed\", or any Muzekit task. One job end to end: load its skill (muzekit-setup, muzekit-templates, muzekit-customize, muzekit-renders, muzekit-go-live or muzekit-user-analytics)."
license: MIT
metadata:
  author: Muzekit
  version: "1.0.0"
  homepage: https://muzekit.com/agents
---

# Muzekit: an image and video editor inside your product

Muzekit is a hosted, white-label design editor. A SaaS product embeds it so its own users make images, PDFs and videos without leaving the product. Templates, brand kits, uploads, versions and renders are stored by Muzekit. The same templates render through an API.

Two kinds of people touch it:

- **Members**: the product's team. They sign in to the Muzekit dashboard (owner, admin, designer, reviewer) and connect AI apps through MCP.
- **End users**: the product's own users. They never sign in to Muzekit. The product's server opens a session for them with its own user id.

## The pieces

| Piece | What it is | Id |
|---|---|---|
| Editor | One editor embedded in one product. The API calls it a workspace | `ws_…` |
| Environment | Test and Live, on every editor, each with its own keys, templates, end users, domains and webhooks | |
| Session | Opens the editor for one end user, in one mode, optionally on one template | `ses_…` |
| End user | A person in the product, matched by the product's own id (`user.id`) | `usr_…` |
| Template | Anything made in the editor: workspace templates (the team's) and user templates (one end user's) | `tpl_…` |
| Template key | A template's stable name (`summer-sale-post`), the same in Test and Live | |
| Render | A PNG, JPG, WEBP, AVIF, PDF or video of a template | `rnd_…` |

Store ids as strings; never parse them. Name templates by their **key** in code: the `tpl_…` id differs between Test and Live, the key does not.

## Connect

**MCP (for the team's own work: templates, settings, renders, end users).** The hosted server signs in with OAuth; there is no key to paste.

```bash
claude mcp add --transport http muzekit https://mcp.muzekit.com/mcp
```

Other clients take the same URL as a remote server (Streamable HTTP). On the sign-in page the member picks the editors and, for each, **Read only**, **Design** or **Manage**, plus **Live changes**. A call can do what the member's role allows and what they allowed, whichever is less. Docs: https://muzekit.com/docs/mcp

**REST API (for the product's server).** `https://api.muzekit.com/v1`, with a secret key as a bearer token. Reference: https://muzekit.com/docs/api-reference.md and the OpenAPI spec at https://muzekit.com/openapi.json

## Rules for keys

- Secret keys are `mk_test_…` (Test) and `mk_live_…` (Live). A key only sees its own environment.
- Never ask the user to paste a key into the chat. They put it in their server's environment file themselves, as `MUZEKIT_SECRET_KEY`.
- Never write a key into code, a commit, a public env variable (`NEXT_PUBLIC_`, `VITE_`), browser code or a URL.
- Keys don't work on MCP, and MCP never makes keys. Keys, billing, webhook signing secrets, transfers and deleting an editor are dashboard only.

## Test and Live

Build in Test. `http://` pages on `localhost`, `127.0.0.1` and private network addresses open the editor with a Test key on any port, free up to fair use; `https://localhost` must be listed under Test domains. Test renders are free, watermarked `TEST` and kept 7 days. A Live key never opens on localhost and needs the app's domain under **Live domains**. **Copy to Live** moves templates (matched by key), the look, Features and settings. Every MCP tool takes `environment` (Test when left out); change Live only when the user asks for Live.

## Reading MCP results

Every tool takes `editor`: a slug from `list_editors`, optional when one editor is connected. Results carry `next`, one line on what is true now, and often `action` (`{ label, url }`). Show the action link to the user first, as its label and the plain URL, and let `next` decide your next step.

A refused call says why: the member's role, what the connection allows, or the plan. Don't retry it; tell the user what would allow it (a different role, reconnecting with **Design**, **Manage** or **Live changes**, or the dashboard). Don't quote prices or plan names; point to https://muzekit.com/pricing when the plan is the reason.

## Errors you meet first

| Code | Where | What to do |
|---|---|---|
| `client_secret_unavailable` | Browser | The session route failed, or returned the whole JSON instead of the `client_secret` string |
| `origin_not_allowed` | Browser | The page's origin isn't in Test domains or Live domains. Localhost needs a Test key and `http://` |
| `editor_unreachable` | Browser | The page's Content-Security-Policy blocks the editor: allow `https://editor.muzekit.com` in `frame-src` and `script-src` |
| `session_expired` | Browser | 12 hours passed: `editor.destroy()`, then mount again |
| `revision_conflict` | API, MCP, browser | The document changed since it was read: read again, reapply, save again |
| `402` on `POST /v1/sessions` | Server | No plan, sessions used up, or the localhost cap reached. Tell the user; the dashboard shows which |
| `400 invalid_request` | Server | Often `null` or `""` in `user.name` or `user.email`: leave the field out instead |

Every code: https://muzekit.com/docs/errors.md

## Which skill for which job

| Job | Skill |
|---|---|
| Add the editor to an app, or fix one that won't open | `muzekit-setup` |
| Build or edit templates, fields and locked layers; library templates | `muzekit-templates` |
| The editor's look, features, labels, language, buttons, brand kit, custom domain | `muzekit-customize` |
| Render files with the API, render on save, webhooks | `muzekit-renders` |
| Move from Test to Live | `muzekit-go-live` |
| End-user activity, sessions and credits left, what the team and its AI apps changed | `muzekit-user-analytics` |

Every docs page has a markdown version: add `.md` to its URL. The whole site in one file: https://muzekit.com/llms-full.txt
