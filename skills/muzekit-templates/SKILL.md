---
name: muzekit-templates
description: "Build and manage the templates a Muzekit editor offers its end users: pick or copy ready-made library templates, create templates with stable keys, read and edit a template's document safely with its revision, bring back an older version, make a fresh copy per end user for fill mode, share a view link, and look at what one end user designed. Use when: \"add starter templates to my editor\", \"make a template for our users\", \"change the headline in this Muzekit template\", \"give each customer their own copy\", \"set up fill-in templates\", \"what did this user design\". NOT for rendering files (muzekit-renders) or the editor's look and features (muzekit-customize)."
license: MIT
metadata:
  author: Muzekit
  version: "1.0.0"
  homepage: https://muzekit.com/docs/templates
---

# Templates for a Muzekit editor

Load the `muzekit` skill too. Work in Test unless the user asks for Live; Copy to Live moves templates across later (`muzekit-go-live`).

## Two kinds

- **Workspace templates**: the team's. End users start from them in the editor's Templates picker. `list_templates`.
- **User templates**: one end user's designs, made in their sessions. `list_templates` with `user` (their `usr_…` id), or `list_user_designs`.

Every workspace template has a **key** (`summer-sale-post`): lowercase letters, numbers, dots, dashes and underscores, up to 100. Code and Copy to Live name templates by key, so give every template one that says what it is.

## Start from the library

Muzekit has ready-made templates by category. Two ways to use one:

| Tool | What happens |
|---|---|
| `pick_library_template` | Offers it as it is to every end user, in Test and Live. `unpick_library_template` stops offering it; designs made from it stay |
| `copy_library_template` | Copies it into this environment's templates to edit as your own |

Flow: `list_library` with `q` (or a `category`) → show the user a few with their previews → pick or copy the ones they choose. Both count toward the plan's library templates; a refusal says when the limit is reached.

## Create and edit

- **New:** `create_template` with `name`, `key` and `tags`: blank (1080 × 1080) or from a whole document.
- **Rename, rekey, retag:** `update_template` (never the design).
- **Copy:** `duplicate_template` makes a new template with its own key.

To change a design:

1. `get_template_document`: the document and its `revision`.
2. Change only what was asked, in place. Keep every other layer, id and property as it was. When adding a layer, copy the shape of an existing one of the same kind in that document rather than inventing fields.
3. `update_template_document` with the whole document and the `revision` you read.
4. `revision_conflict` means someone saved in between: read again, reapply the change, send again. Never force over another person's save.

Documents hold at most 100 pages, 500 layers a page and 5 MB. Images and fonts go in as uploaded files (`create_asset_upload`), not `data:` URLs; only small plain-text SVGs may be inline.

Versions: `list_template_versions`, then `get_template_version_document` to compare or bring one back (save it with `update_template_document`).

## Fields and locked layers

- A **field** is a text or image layer the team marked **Fillable field** in the dashboard's template editor. `get_template_parameters` lists every key a render can change, with its type, page and current value.
- **Lock for users** (a layer's menu in the dashboard editor) stops end users selecting, moving or changing it, in their own copies too; a save that changes it is refused with `layer_locked`.

Point the user to the dashboard's template editor for both: marking fields and locking layers is a designer's choice made by eye.

## Fill mode: one copy per end user

In a `fill` session the end user sees a locked layout and a **Fill in** panel with the template's fields. Their first change saves their own copy; the template never changes, and a later `fill` session on the same template reopens their latest copy.

For a fresh copy each time (one flyer per listing): `duplicate_template` with `user` set to their `usr_…` id, then the product's server opens a `fill` session on the copy's `tpl_…` id. Docs: https://muzekit.com/docs/editor-modes.md

## Look at what users made

- `list_users` (`q` finds one by the product's id, name or email) → `list_user_designs`.
- `open_review_session` gives a view-only session on one design for the product's own page to mount. It answers a single-use `client_secret`, not a link.
- `share_template` makes a link anyone can open to view (or play, for video) for 1 to 365 days.

## Before you finish

- Name each template you made or changed, with its key and preview.
- Say it is in Test, and that **Copy to Live** moves it (`muzekit-go-live`).
- Deleting (`delete_template`) removes it from every end user's picker and stops renders by its key: confirm first.
