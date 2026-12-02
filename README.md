# Muzekit Agent Skills

[![Muzekit agents and MCP server: Claude, ChatGPT, Cursor, Codex, Gemini, VS Code and more](.github/images/agents.jpg)](https://muzekit.com/agents)

Skills that let Claude Code, Codex, Cursor, Gemini CLI, OpenClaw and other coding agents add [Muzekit](https://muzekit.com), the white-label image and video editor, to your app, and then run it: build the templates your users start from, match the editor to your brand, render images, PDFs and videos, and go live. Each skill covers one job.

```bash
npx skills add muzekit-hq/muzekit-agent-skills
claude mcp add --transport http muzekit https://mcp.muzekit.com/mcp
```

- The skills are plain Markdown, with no hooks, no local executables and no telemetry.
- There's no API key to paste. The hosted MCP server signs in with OAuth, and you choose which editors the agent may touch and what it may do in each.
- The agent never sees your secret key. It asks you to put your Test key in your server's env file yourself.
- Works in Test by default. Nothing changes in Live unless you ask and allowed **Live changes**.
- Needs a Muzekit editor ([sign up](https://muzekit.com/signup)). Try the editor first on the [live demo](https://muzekit.com/demo?utm_source=github&utm_medium=skills&utm_campaign=muzekit-agent-skills).

## Skills

| Skill | What it does |
| --- | --- |
| [`muzekit-setup`](skills/muzekit-setup/SKILL.md) | Adds the editor to your app for your stack: a session route behind your sign-in and a page that mounts the editor. Also fixes an editor that won't open |
| [`muzekit-templates`](skills/muzekit-templates/SKILL.md) | Starter templates from the library, new templates with keys, safe document edits, fill-in templates and one copy per user |
| [`muzekit-customize`](skills/muzekit-customize/SKILL.md) | Theme, logo and accent; tools, panels, downloads and AI features; labels and language; your own buttons; brand kit; a custom domain |
| [`muzekit-renders`](skills/muzekit-renders/SKILL.md) | Renders to PNG, PDF, MP4 and more, in batches and at other sizes; render on save; signed webhooks to your server |
| [`muzekit-go-live`](skills/muzekit-go-live/SKILL.md) | Copy to Live, production domains, the Live key, Live webhooks and the first Live session |
| [`muzekit-user-analytics`](skills/muzekit-user-analytics/SKILL.md) | What your users do in the editor, one user's sessions and AI credits, what's left this period, and what your team and its AI apps changed |
| [`muzekit`](skills/muzekit/SKILL.md) | The base skill every other one loads: the pieces, Test and Live, the rules for keys, and the errors you hit first |

Try one of these prompts in your project:

```text
Add the Muzekit editor to this app, on an /editor page for signed-in users.
Add three Instagram templates from the Muzekit library and give our users a Send to CRM button.
Render every design our users save as a PDF and post it to /webhooks/muzekit.
We're ready to launch: copy our editor to Live.
How many people used the editor this week, and how many sessions are left this month?
```

## Install

Every option installs the same two things: the skills in `skills/` and the hosted Muzekit MCP server at `https://mcp.muzekit.com/mcp`.

### Any agent with Agent Skills (skills.sh)

```bash
npx skills add muzekit-hq/muzekit-agent-skills
```

Then add the MCP server to your agent. Its docs page shows the setup for each client: [muzekit.com/docs/mcp](https://muzekit.com/docs/mcp).

### Claude Code

```bash
claude plugin marketplace add Muzekit-HQ/muzekit-agent-skills
claude plugin install muzekit@muzekit
```

The plugin adds the MCP server too. Run `/mcp` and choose **Authenticate** to sign in.

### Codex

```bash
codex plugin marketplace add Muzekit-HQ/muzekit-agent-skills
```

Then open the Plugins directory, pick the **Muzekit** marketplace and install **Muzekit**.

### Cursor

Teams can import this repo under Dashboard › Plugins & MCPs › Add Marketplace › Import from Repo. Or add only the MCP server under **Settings › MCP**:

```json
{ "mcpServers": { "muzekit": { "url": "https://mcp.muzekit.com/mcp" } } }
```

### GitHub Copilot CLI and VS Code

```bash
copilot plugin install Muzekit-HQ/muzekit-agent-skills
```

In VS Code, run **Chat: Install Plugin From Source** with `https://github.com/Muzekit-HQ/muzekit-agent-skills`.

### Gemini CLI

```bash
gemini extensions install https://github.com/Muzekit-HQ/muzekit-agent-skills
```

### Claude.ai and ChatGPT

Add `https://mcp.muzekit.com/mcp` as a custom connector (Claude: **Settings › Connectors**; ChatGPT: **Settings › Apps**).

## What the agent can and can't do

The MCP server lets the agent do what your role allows and what you allowed when you connected, whichever is less. Everything it changes shows in your editor's audit log as you, through the app. These stay in the dashboard only: billing, API keys, webhook signing secrets, and transferring or deleting an editor.

## Starter apps

Working apps the setup skill points to, one per stack: [Muzekit starters](https://github.com/Muzekit-HQ/muzekit-starters) (React, Next.js, Angular, plain JavaScript and a React video editor).

## Docs

- [Quick start](https://muzekit.com/docs/quick-start)
- [Framework guides](https://muzekit.com/docs/examples)
- [MCP server](https://muzekit.com/docs/mcp)
- [API reference](https://muzekit.com/docs/api-reference)
- [llms.txt](https://muzekit.com/llms.txt) (every docs page also comes as Markdown: add `.md` to its URL)

## Contributing

Run `./scripts/check.sh` before a pull request. It checks every manifest, the skill frontmatter and the wording.

## License

MIT. The editor itself runs on [Muzekit](https://muzekit.com) and needs a Muzekit account.
