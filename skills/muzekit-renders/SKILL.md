---
name: muzekit-renders
description: "Get files out of Muzekit: render a template to PNG, JPG, WEBP, AVIF, PDF or video (MP4, WEBM, GIF, MOV) with new values, at other sizes, in batches of up to 100; render every saved design automatically (render on save); and receive the files on the product's server through signed webhooks. Covers parameter keys (page1@headline), queued renders (202), Test watermarks, storing what users design, and checking webhook signatures. Use when: \"render this Muzekit template\", \"export what my users design\", \"make a PDF of every saved design\", \"send renders to our server\", \"verify Muzekit webhooks\", \"my modification is ignored\"."
license: MIT
metadata:
  author: Muzekit
  version: "1.0.0"
  homepage: https://muzekit.com/docs/api-reference/renders-create
---

# Render files and receive them

Load the `muzekit` skill too. Renders use the same engine as the editor's downloads, so files match what users see.

## One render

From a chat: `get_template_parameters` → `render` with the template (`tpl_…` id or key), `format` and `modifications`.

From the product's server:

```js
const res = await fetch("https://api.muzekit.com/v1/renders", {
  method: "POST",
  headers: { Authorization: `Bearer ${process.env.MUZEKIT_SECRET_KEY}`, "Content-Type": "application/json" },
  body: JSON.stringify({ template: "summer-sale-post", format: "png", modifications: { headline: "Summer sale" } }),
});
const render = await res.json(); // render.outputs[].url
```

| Field | Notes |
|---|---|
| `template` | `tpl_…` id or key; prefer the key in code (it is the same in Test and Live) |
| `format` | `png` (default), `jpg`, `webp`, `avif`, `pdf`, `mp4`, `webm`, `gif`, `mov`, `mkv` |
| `modifications` | Keys from `get_template_parameters`. Multi-page templates need the page on every key, page 1 included: `page1@headline`. Sub-properties after a dot: `headline.color` |
| `pages`, `scale`, `quality` | Some pages (`[1, 3]`), up to 4× size, 1 to 100 for lossy formats |
| `size`, `extraSizes` | Another size (`"instagram-story"`, `"1080x1920"`) or up to 10 extra copies; the layout is solved again for each shape |
| `pdf` | `margin`, `title`, `colorMode` (`rgb`, `cmyk`) and more |

Keys that match no parameter don't fail the render: they come back in `warnings`. When a value "is ignored", read `warnings` first; the usual cause is a missing `page1@` prefix.

**AI values:** `"headline.prompt": "A five-word summer sale headline"` writes the text; on an image layer it makes a picture. Add `"<key>.promptMode": "update"` to edit instead of replace. These spend AI credits. The Muzekit connector in Claude doesn't take `.prompt` keys: write the text yourself and send it as the value, and send an image URL for a picture.

## Waiting

Images and PDFs answer `201` with the files. Video, long renders and more than 20 pages answer `202` with `status` `queued` or `processing`: poll `get_render` (or `GET /v1/renders/{id}`) until `succeeded`, or send `Prefer: wait` to hold the request. Webhooks avoid polling (below).

## Many at once

`render_batch` (or `POST /v1/renders/batch`): one template, up to 100 sets of values, each its own render, in the background. Say how many renders it makes before sending; each spends credits in Live.

## Test and Live

Test renders are free, watermarked `TEST`, kept 7 days, up to 500 a day (50 videos). Live renders spend API credits: an image 1 a page, a PDF 1, a video 1 a second. Files are kept for the plan's days (`expires_at`): copy them to the product's own storage if needed longer.

## What end users design

Store the `template` id from the SDK's `save` event against the user. Then either render it on demand as above, or render every save:

1. `set_render_on_save` with a `format` (`png`, `jpg`, `webp`, `pdf` or `mp4`; `null` turns it off). Muzekit renders about ten seconds after saves stop. Saves made by the team in the dashboard don't render.
2. `create_webhook` with the product's public https URL and `render.succeeded` (and `render.failed`). Its signing secret is only in the dashboard (Webhooks): the user copies it into their server's env as, say, `MUZEKIT_WEBHOOK_SECRET`.
3. `send_test_webhook` checks the endpoint end to end.

To receive events on a laptop, point a tunnel at the local server: endpoints must be public https.

## Check every webhook

`Muzekit-Signature: t=<unix seconds>,v1=<hex>`, where `v1` is HMAC-SHA256 of `${t}.${rawBody}` keyed with the whole `whsec_…` secret.

```js
import { createHmac, timingSafeEqual } from "node:crypto";

export function verifyMuzekit(header, rawBody, secret) {
  const parts = Object.fromEntries(header.split(",").map((p) => p.split("=")));
  const expected = createHmac("sha256", secret).update(`${parts.t}.${rawBody}`).digest("hex");
  const ok = parts.v1?.length === expected.length && timingSafeEqual(Buffer.from(parts.v1), Buffer.from(expected));
  return ok && Math.abs(Date.now() / 1000 - Number(parts.t)) < 300;
}
```

- Use the raw body, before JSON parsing (in Express, `express.raw({ type: "application/json" })` on that route).
- Answer 2xx within five seconds; do slow work after answering. Redirects count as failures.
- Retries keep the same event `id`: store handled ids and skip repeats.

`render.succeeded` carries `render`, `template`, `revision`, `trigger` (`api`, `save` or `download`), `format` and `outputs`. Other events: `template.created`, `template.updated`, `template.deleted`, `user.created`, `session.started`, `render.failed`. Docs: https://muzekit.com/docs/webhooks.md

Webhooks and render on save are per environment. Copy to Live copies render on save, never webhook endpoints: add the Live endpoint and its secret separately (`muzekit-go-live`).
