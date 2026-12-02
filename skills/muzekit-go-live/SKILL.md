---
name: muzekit-go-live
description: "Take a Muzekit editor from Test to Live for real users: preview and run Copy to Live (templates by key, look, features and settings), handle conflicts, set the production domains the editor may open on, swap in the Live key on the server, add Live webhooks and their secret, check the Content-Security-Policy, and confirm the first Live session. Use when: \"go live with Muzekit\", \"deploy the editor to production\", \"copy my templates to Live\", \"the editor works on localhost but not in production\", \"origin_not_allowed in production\"."
license: MIT
metadata:
  author: Muzekit
  version: "1.0.0"
  homepage: https://muzekit.com/docs/environments
---

# Go live with Muzekit

Load the `muzekit` skill too. Test and Live share nothing but the brand kit, library picks, members and the plan: each has its own keys, templates, end users, domains, webhooks and settings. Going live is moving the right things across and pointing the product at Live.

Confirm each step that changes Live with the user before running it. Live changes need a connection with **Manage** and **Live changes**; without them, give the user the dashboard step instead.

## Checklist

1. **The setup works in Test.** `get_setup_status` shows a session from the product's own app. If not, finish `muzekit-setup` first.
2. **Templates have keys.** Copy to Live matches templates by key and skips any without one. `list_templates` in Test; give missing ones a key with `update_template`.
3. **Preview the copy.** `copy_to_live_plan` lists each template as new, changed, conflict or unchanged, and each setting. Show the user the plan. A **conflict** is a Live template edited since the last copy: it stays as it is unless its key goes in `overwrite`.
4. **Copy.** `copy_to_live` (with `overwrite` and `skip` as the user chose). It moves templates, the look, Features, download and video formats, the template picker, fonts, language, labels, buttons, page limit and render on save. End users see it at once. It can be undone from the dashboard for 7 days.
5. **Live domains.** The editor opens only inside pages on listed origins. `get_domains` with `environment: "live"`, then `update_domains` with the whole list of https origins, e.g. `["https://app.example.com"]`. A preview or staging host belongs under Test domains instead.
6. **The Live key.** The user creates a Live key (`mk_live_…`) in the dashboard (**API keys**; creating one emails the owner and admins) and sets it as `MUZEKIT_SECRET_KEY` in the production host's environment variables, never in code. No code changes: the same route and page work with either key, and templates are named by key.
7. **Live webhooks.** Endpoints and signing secrets are never copied. `create_webhook` with `environment: "live"` and the production URL; the user copies its new secret from the dashboard into the production env; `send_test_webhook`.
8. **Content-Security-Policy.** If the production site sets one, `frame-src` and `script-src` allow `https://editor.muzekit.com` (and the custom domain, if any).
9. **Check.** Open the editor on the production site, then `get_setup_status`: it shows Live as done once a Live session arrives. `list_sessions` with `environment: "live"` shows it too.

## Never copied

Keys, webhook endpoints and secrets, allowed and custom domains, AI assistant settings, end users and their designs, usage. Set each in Live on its own.

## When production won't open

| Symptom | Cause |
|---|---|
| `origin_not_allowed` | The exact origin (scheme, host, port) isn't under Live domains, or a Test key is deployed |
| 401 from the session route | `MUZEKIT_SECRET_KEY` isn't set on the production host, or the deploy didn't pick it up |
| 402 from the session route | No active plan, or sessions used up: the dashboard says which |
| Blank frame | CSP blocks `https://editor.muzekit.com` |
| Templates missing in Live | Not copied yet, or skipped for having no key |

Docs: https://muzekit.com/docs/environments.md
