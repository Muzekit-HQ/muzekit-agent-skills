---
name: muzekit-customize
description: "Make the Muzekit editor look and behave like part of the user's product: theme, accent color and logo; which tools, panels, downloads and AI features end users get; the template picker; Design tab sections; fonts, language and labels; up to three buttons of your own; page limits; the brand kit (colors, fonts, logos); and a custom domain such as editor.yourproduct.com. Covers editor-wide settings, per-session overrides from the server and what the page can narrow in Muzekit.mount. Use when: \"match the editor to our brand\", \"hide stock photos\", \"turn on video downloads\", \"rename the Templates tab\", \"add a Send to CRM button\", \"add our fonts\", \"put the editor on our domain\"."
license: MIT
metadata:
  author: Muzekit
  version: "1.0.0"
  homepage: https://muzekit.com/docs/editor-modes
---

# Customize the Muzekit editor

Load the `muzekit` skill too. Settings live per environment: change Test, check it in the app on localhost, then Copy to Live (`muzekit-go-live`). The brand kit and library picks are shared by Test and Live, so changing them needs **Live changes** on the connection.

## Three places, from strongest to weakest

| Where | Scope | Use for |
|---|---|---|
| Editor settings (`update_editor_settings`, or dashboard › Customize) | Every session in that environment | The default look and features |
| The session (`POST /v1/sessions` from the product's server: `features`, `formats`, `videoFormats`, `templatePicker`, `inspector`, `fonts`, `maxPages`, `locale`, `labels`, `buttons`) | One session | Plans and roles in the product: a free user without stock, a pro user with AI images |
| The page (`Muzekit.mount` options: `features`, `formats`, `videoFormats`, `templatePicker`) | One page | Narrowing only. The page can't turn on what the session has off |

Anything end users must not get around goes on the session, set by the server. Switches that cost or store something are enforced by Muzekit's servers too.

## Editor settings

Read first with `get_editor_settings`, then send only what changes to `update_editor_settings`:

- `look`: `theme` (`light`, `dark` or `system`; `system` follows the user's device, the best default when the product has both modes), `accent` (hex), `logoUrl` and `logoDarkUrl` (https).
- `features`: switches by key, merged with the stored ones. Common keys: `stock`, `uploads`, `elements`, `insertVideo`, `timeline`, `pages`, `templates`, `share`, `downloads`, `videoDownload`, `removeBackground`, `aiImages`, `voice`, `captions`, `translate`, `agent`, `developer`. The full table: https://muzekit.com/docs/editor-modes.md
- `formats` (`png`, `jpg`, `webp`, `avif`, `pdf`, `html`) and `videoFormats` (`mp4`, `webm`, `gif`, `mov`). These lists replace the stored ones whole.
- `picker` (`panel` or `page`), `pickerOpen` (`blank`, `always`, `never`), `pickerTab` (`auto`, `mine`, `templates`).
- `inspector`: Design tab sections to hide, e.g. `["shadow", "animate"]`.
- `fonts`: `all` or `brand` (brand kit fonts only).
- `language` (`en`, `de`, `es`, `fr`, `pt`, `ru`, `el`) and `labels`: the product's own words by key, e.g. `{ "muzekit.templates": "Designs", "downloads.download": "Export" }`.
- `buttons`: up to three, each `{ id, label, action }` with `action` `event`, `png` or `pdf`. A click sends the page the SDK's `action` event, with the current page as a file when asked:

```js
editor.on("action", (e) => {
  if (e.button === "send-to-crm") uploadToCrm(e.base64, e.mimeType, e.template);
});
```

- `maxPages`: the most pages a design may have.

### Features that cost

Off for end users until turned on, because they spend the editor's API or AI credits: video downloads, remove background, AI images, AI voiceover and sound, translate and the AI design agent (auto captions cost nothing but start off too). Before turning one on, tell the user it spends credits. Don't quote prices. In Test, video downloads are free and watermarked `TEST`.

## Brand kit

Every end user of the editor gets these, in every environment, without code. They can use them, not change them.

- `get_brand` lists colors, fonts and images.
- `add_brand_color` with `value` (hex) and `name`.
- Fonts and logos: `create_asset_upload` with `brand: true` (and `family` for a font, one file per weight), then PUT the file to the link it answers.
- `update_brand_item` renames or retags; `delete_brand_item` removes (a font or image designs still use needs `force`: confirm first, those designs lose it).

## Custom domain

The editor can open on a subdomain the product owns, such as `editor.yourproduct.com`, and end users' AI apps connect there too.

1. `add_custom_domain` with the subdomain, in the environment it serves (usually Live).
2. Give the user the CNAME record it answers to set at their DNS host. On Cloudflare: **DNS only**, or add the TXT record it shows to stay proxied.
3. `check_custom_domain` until it is active.

Nothing changes in the product's code: sessions carry the domain and the SDK opens the editor there, falling back to `editor.muzekit.com`. Keep `https://editor.muzekit.com` in the page's `frame-src`. The plan sets how many custom domains an editor may have; a refusal says so. Docs: https://muzekit.com/docs/custom-domains.md

## Before you finish

Say what changed and in which environment, and that the user sees it on their next editor open. List what needs **Copy to Live** to reach real users.
