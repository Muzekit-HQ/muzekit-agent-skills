---
name: muzekit-setup
description: "Add the Muzekit image and video editor to the user's own app, for their signed-in users: pick the stack from the repo, get the exact files from the MCP setup guide, add a server route that opens a session with the secret key and a page that mounts the editor, have the user put their Test key in the server env themselves, run it, and confirm the editor opened. Works for Next.js, React, Vue, Nuxt, SvelteKit, Angular, Astro, Express, Rails, Laravel, PHP, Django, Flask, FastAPI, Go and plain HTML. Also fixes an editor that won't open (client_secret_unavailable, origin_not_allowed, a blank frame, CSP). Use when: \"add Muzekit to this app\", \"embed an image editor\", \"add a video editor to my SaaS\", \"set up the Muzekit SDK\", \"the editor doesn't load\"."
license: MIT
metadata:
  author: Muzekit
  version: "1.0.0"
  homepage: https://muzekit.com/docs/quick-start
---

# Add the Muzekit editor to an app

The whole integration is two pieces, in the user's own code:

1. **A server route**, `POST /api/muzekit-session`, behind their existing sign-in. It calls `POST https://api.muzekit.com/v1/sessions` with `Authorization: Bearer $MUZEKIT_SECRET_KEY` and the signed-in user, and answers `{ "client_secret": "…" }`.
2. **A page** that loads `https://editor.muzekit.com/sdk/v1.js` and calls `Muzekit.mount(element, { fetchClientSecret })`.

Load the `muzekit` skill too for keys, Test and Live, and errors.

## Steps

1. **Read the repo** and pick the stack. The setup guide takes one of: `nextjs-app`, `nextjs-pages`, `react-router`, `react`, `nuxt`, `vue`, `sveltekit`, `angular`, `astro`, `express`, `rails`, `laravel`, `php`, `django`, `flask`, `fastapi`, `go`, `html`, `other`. A frontend-only SPA (React, Vue, Angular) needs its backend too: find it (Express, Rails, a Python API) and put the route there.
2. **Call `get_setup_guide`** with `stack`, plus `page` (the path for the editor, `/editor` by default) and `mode` (`design`, or `fill` for a form over one template). It answers the exact files and the env file to use. Without the MCP server, use the same files from https://muzekit.com/docs/examples.md (one page per stack).
3. **Add the files, adapted to their code.** Replace the placeholder user with their real one: the session's `user.id` is their own stable id for the person (designs and uploads follow it); send `name` and `email` only when they have them (never `null` or `""`). Keep their folder layout, router and auth middleware.
4. **The key.** Ask the user to copy their Test key (`mk_test_…`, dashboard › **API keys**) into `MUZEKIT_SECRET_KEY` in their server's env file themselves. Never ask for it in the chat, never commit it, never give it a public prefix. Check the env file is in `.gitignore`.
5. **Run the app** and open the page on `http://localhost` (any port). Restart the dev server after adding the key.
6. **Call `get_setup_status`.** It confirms the first session arrived from their app, and lists what is left (a starter template, the look, Copy to Live, Live). Offer the next step from it: `muzekit-templates`, `muzekit-customize` or `muzekit-go-live`.

## Framework notes

| Stack | Watch for |
|---|---|
| Next.js App Router | Route Handler in `app/api/muzekit-session/route.ts`; the editor in a Client Component (`"use client"`), mounted in `useEffect` |
| Next.js Pages Router | API Route in `pages/api/`; load the editor with `next/dynamic` and `ssr: false` |
| React, Vue (Vite) | Proxy `/api` to the backend in `vite.config` so the browser calls one origin and sends the user's cookie |
| Angular | Standalone component, mount in `ngAfterViewInit` and `destroy()` in `ngOnDestroy`; type handlers `(e: any)` in strict mode; `proxy.conf.json` for `ng serve` |
| Nuxt | Nitro route `server/api/muzekit-session.post.js` reads `process.env.MUZEKIT_SECRET_KEY`; the editor in a `.client.vue` component |
| SvelteKit | `+server.js` endpoint reads the key with `import { env } from "$env/dynamic/private"`; mount in `onMount` |
| Astro | Server output; an on-demand endpoint reads `import.meta.env.MUZEKIT_SECRET_KEY`; an inline script mounts the editor |
| Rails, Laravel, Django | Send the framework's CSRF token with the `POST` from the page |

Components call `editor.destroy()` on unmount, which removes the iframe and its handlers.

## Starter apps to copy from

Working apps with the route, the page and deploy buttons: https://github.com/Muzekit-HQ/muzekit-starters

| Stack | Repo |
|---|---|
| React (Vite + Express) | https://github.com/Muzekit-HQ/muzekit-react-image-editor |
| Next.js App Router | https://github.com/Muzekit-HQ/muzekit-nextjs-image-editor |
| Angular | https://github.com/Muzekit-HQ/muzekit-angular-image-editor |
| Plain JavaScript (one script tag) | https://github.com/Muzekit-HQ/muzekit-javascript-image-editor |
| React video editor (MP4, WEBM, GIF) | https://github.com/Muzekit-HQ/muzekit-react-video-editor |

## Hear what users do

```js
const editor = Muzekit.mount("#editor", {
  fetchClientSecret: () =>
    fetch("/api/muzekit-session", { method: "POST" }).then((r) => r.json()).then((s) => s.client_secret),
  on: {
    save: (e) => saveDesignForUser(e.template), // tpl_… id; created is true on a new design
    download: (e) => track("download", e.format),
    error: (e) => console.error("Muzekit", e.code, e.message),
  },
});
```

Store `template` from `save` against the user to reopen it later (`template` on the next session). Events and methods: https://muzekit.com/docs/embed-sdk.md

## When it won't open

1. **Session route.** Call it directly: it must answer 200 with `{ "client_secret": "…" }`. A 401 from Muzekit (`missing_api_key`, `invalid_api_key`) means the key isn't in the server's environment or was revoked; a 402 is the plan (tell the user, the dashboard says which); a 400 names the bad field.
2. **`fetchClientSecret`** must return the string, not the JSON object (`client_secret_unavailable`).
3. **`origin_not_allowed`**: a Test key opens only on `http://localhost`, `127.0.0.1` and private addresses, or on domains under Test domains (`https://localhost` included). A Live key needs the exact origin under Live domains (`update_domains` with `environment: "live"`, or the dashboard's Custom Domains page).
4. **Blank frame or `editor_unreachable`**: the page's Content-Security-Policy needs `https://editor.muzekit.com` in `frame-src` and `script-src`.
5. **Zero height**: the editor fills its element; give the element a height (`100%` of a sized parent, or `720px`).
6. Still stuck: `get_request_log` shows the session calls Muzekit received and their answers.
