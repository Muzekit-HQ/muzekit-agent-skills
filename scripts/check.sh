#!/usr/bin/env bash
# Validate every manifest and skill in this repo, offline, with python3 only.
# Checks: JSON syntax, one name and version everywhere, one MCP URL, skill lists,
# skill frontmatter (Agent Skills spec + Claude.ai upload limits), asset paths and wording.
# When `claude` or `clawhub` is on PATH it also runs their validators.
#
# Usage: ./scripts/check.sh               exit 1 on any error
#        SKIP_TOOLS=1 ./scripts/check.sh  skip the claude / clawhub CLI validators
set -euo pipefail
cd "$(dirname "$0")/.."

python3 -I - <<'PY'
import json, os, re, sys

errors, warnings = [], []
err, warn = errors.append, warnings.append
MCP_URL = "https://mcp.muzekit.com/mcp"

def load(path):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except FileNotFoundError:
        err(f"{path}: missing")
    except json.JSONDecodeError as e:
        err(f"{path}: invalid JSON ({e})")

def exists(rel, where):
    if not os.path.exists(rel.removeprefix("./")):
        err(f"{where}: path {rel!r} does not exist")

SKILLS = sorted(d for d in os.listdir("skills") if os.path.isfile(f"skills/{d}/SKILL.md"))
for d in os.listdir("skills"):
    if os.path.isdir(f"skills/{d}") and d not in SKILLS:
        err(f"skills/{d}: no SKILL.md")

FILES = [".claude-plugin/plugin.json", ".claude-plugin/marketplace.json", ".codex-plugin/plugin.json",
         ".cursor-plugin/plugin.json", ".agents/plugins/marketplace.json", "gemini-extension.json",
         "openclaw.plugin.json", "package.json", "plugin.json", "mcp.json", ".mcp.json", "context7.json"]
M = {p: load(p) for p in FILES}
if any(v is None for v in M.values()):
    print("\n".join("ERROR " + e for e in errors)); sys.exit(1)

# One name, one version.
versions = {p: M[p].get("version") for p in [".claude-plugin/plugin.json", ".codex-plugin/plugin.json",
            ".cursor-plugin/plugin.json", "gemini-extension.json", "openclaw.plugin.json", "package.json", "plugin.json"]}
versions["claude marketplace entry"] = M[".claude-plugin/marketplace.json"]["plugins"][0].get("version")
if len(set(versions.values())) != 1:
    err("versions differ: " + ", ".join(f"{k}={v}" for k, v in versions.items()))
VERSION = M["plugin.json"].get("version")
if not re.fullmatch(r"\d+\.\d+\.\d+", str(VERSION)):
    err(f"plugin version {VERSION!r} is not x.y.z")
names = {p: M[p].get("name") for p in [".claude-plugin/plugin.json", ".codex-plugin/plugin.json",
         ".cursor-plugin/plugin.json", "gemini-extension.json", "package.json", "plugin.json"]}
names["openclaw id"] = M["openclaw.plugin.json"].get("id")
names["claude marketplace entry"] = M[".claude-plugin/marketplace.json"]["plugins"][0].get("name")
names["codex marketplace entry"] = M[".agents/plugins/marketplace.json"]["plugins"][0].get("name")
if set(names.values()) != {"muzekit"}:
    err("plugin names differ: " + ", ".join(f"{k}={v}" for k, v in names.items()))

# One MCP server, the same URL everywhere.
urls = {
    ".mcp.json": M[".mcp.json"]["mcpServers"]["muzekit"].get("url"),
    "mcp.json": M["mcp.json"]["mcpServers"]["muzekit"].get("url"),
    "gemini-extension.json": M["gemini-extension.json"]["mcpServers"]["muzekit"].get("httpUrl"),
    "openclaw.plugin.json": M["openclaw.plugin.json"]["mcpServers"]["muzekit"].get("url"),
}
for p, u in urls.items():
    if u != MCP_URL: err(f"{p}: MCP url {u!r} != {MCP_URL}")
if M[".mcp.json"]["mcpServers"]["muzekit"].get("type") != "http": err(".mcp.json: type must be http")
if M["mcp.json"]["mcpServers"]["muzekit"].get("type") != "streamable-http": err("mcp.json: type must be streamable-http")
for p in (".mcp.json", "mcp.json"):
    if M[p]["mcpServers"]["muzekit"].get("headers"): err(f"{p}: no fixed headers (directories reject credentials)")

# Skill lists match skills/.
listed = sorted(s.removeprefix("./skills/") for s in M[".claude-plugin/marketplace.json"]["plugins"][0].get("skills", []))
if listed != SKILLS: err(f".claude-plugin/marketplace.json skills {listed} != {SKILLS}")
listed = sorted(s.removeprefix("skills/") for s in M["openclaw.plugin.json"].get("skills", []))
if listed != SKILLS: err(f"openclaw.plugin.json skills {listed} != {SKILLS}")
if len(M["openclaw.plugin.json"].get("categories", [])) != 1: err("openclaw.plugin.json: exactly one category")

# Asset paths.
exists(M[".claude-plugin/plugin.json"]["icon"], ".claude-plugin/plugin.json icon")
exists(M[".cursor-plugin/plugin.json"]["logo"], ".cursor-plugin/plugin.json logo")
for p in (".codex-plugin/plugin.json", "plugin.json"):
    i = M[p]["interface"] if p.startswith(".codex") else M[p]["extensions"]["com.openai"]["interface"]
    exists(i["composerIcon"], f"{p} composerIcon"); exists(i["logo"], f"{p} logo")
if os.path.getsize("assets/icon.png") > 512 * 1024: err("assets/icon.png: over 512 KiB (ClawHub)")

# Skills: Agent Skills spec and Claude.ai upload limits.
for slug in SKILLS:
    path = f"skills/{slug}/SKILL.md"
    text = open(path, encoding="utf-8").read()
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not m: err(f"{path}: no YAML frontmatter"); continue
    fm = m.group(1)
    def field(key):
        f = re.search(rf"^{key}:\s*(.*)$", fm, re.M)
        if not f: return None
        v = f.group(1).strip()
        if v.startswith('"'):
            try: return json.loads(v)
            except json.JSONDecodeError: err(f"{path}: {key} is not a valid double-quoted string"); return v
        return v
    name, desc = field("name"), field("description")
    if name != slug: err(f"{path}: name {name!r} != folder {slug!r}")
    if not desc: err(f"{path}: description missing")
    elif len(desc) > 1024: err(f"{path}: description is {len(desc)} chars, max 1024")
    elif re.search(r"[<>]", desc): err(f"{path}: description must not contain < or >")
    if not re.search(r'^  version: "\d+\.\d+\.\d+"$', fm, re.M): err(f"{path}: metadata.version missing")
    extra = [k for k in re.findall(r"^([A-Za-z0-9_-]+):", fm, re.M)
             if k not in {"name", "description", "license", "compatibility", "metadata", "allowed-tools"}]
    if extra: err(f"{path}: frontmatter keys outside the Agent Skills spec: {extra}")
    if text.count("\n") > 500: warn(f"{path}: over 500 lines")
    for other in re.findall(r"`(muzekit(?:-[a-z]+)*)`", text):
        if other.startswith("muzekit-") and other not in SKILLS and not other.startswith("muzekit-react") \
           and other not in ("muzekit-session", "muzekit-starters", "muzekit-demo"):
            err(f"{path}: names skill {other!r}, which does not exist")

# Wording: no em dashes, no prices, no other products.
banned = [("—", "an em dash"), (r"\$\d", "a price"), (r"\bOrshot\b", "Orshot"), (r"\bCanva\b", "Canva"),
          (r"\bPolotno\b", "Polotno"), (r"\bIMG\.LY\b", "IMG.LY")]
for dirpath, dirnames, files in os.walk("."):
    dirnames[:] = [d for d in dirnames if d not in (".git", "dist", "node_modules")]
    for fn in files:
        p = os.path.join(dirpath, fn)
        if fn in (".DS_Store", "Thumbs.db"): err(f"{p}: system file"); continue
        if not fn.endswith((".md", ".json")): continue
        t = open(p, encoding="utf-8").read()
        for pat, label in banned:
            if re.search(pat, t): err(f"{p}: contains {label}")

for w in warnings: print("warn  " + w)
for e in errors: print("ERROR " + e)
print(f"{len(SKILLS)} skills, version {VERSION}: {len(errors)} errors, {len(warnings)} warnings")
sys.exit(1 if errors else 0)
PY

if [[ -z "${SKIP_TOOLS:-}" ]]; then
  if command -v claude >/dev/null 2>&1; then
    echo "claude plugin validate --strict"
    claude plugin validate --strict . | tail -1
  fi
  if command -v clawhub >/dev/null 2>&1; then
    echo "clawhub package validate"
    clawhub package validate . --out "${TMPDIR:-/tmp}/muzekit-plugin-reports" | head -4
  fi
fi
