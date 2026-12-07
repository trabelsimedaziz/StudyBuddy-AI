# Tool setup — the same kit in every agent

You don't need all of these. Pick **one** agent tool. The repo files are identical for everyone.

## Common steps (every tool)

1. Clone the repo and run `flutter pub get`.
2. Install the chosen skills once (see `skills-catalog.md`). They are committed, so classmates get them with `git pull`.
3. Configure the MCP servers for **your** tool (see `mcp.md`).
4. Open a new agent session at the **project root** and run the check prompt:

```text
Without changing any file, tell me:
1. which instruction files you loaded (AGENTS.md? CLAUDE.md? rules?),
2. which skills you can see,
3. which MCP servers and tools you can use,
4. in 3 lines, what StudyBuddy is and which spec comes first.
```

If a line comes back empty, fix that layer before coding.

## What each tool reads automatically

| Tool | Instructions | Rules | Skills folder(s) | MCP config |
|---|---|---|---|---|
| **Antigravity** | `AGENTS.md` | `.agents/rules/*.md` (auto, by `trigger`) | `.agents/skills/` | `.agents/mcp_config.json` |
| **Claude Code** | `CLAUDE.md` → imports `AGENTS.md` | through AGENTS.md pointers | `.claude/skills/` | `claude mcp add` / `.mcp.json` |
| **Cursor** | `AGENTS.md` | through AGENTS.md pointers | `.agents/skills/`, `.cursor/skills/` (also reads `.claude/skills/`) | `.cursor/mcp.json` |
| **Codex** | `AGENTS.md` | through AGENTS.md pointers | `.agents/skills/` | `~/.codex/config.toml` |
| **GitHub Copilot** | `AGENTS.md` | through AGENTS.md pointers | `.github/skills/`, `.claude/skills/`, `.agents/skills/` | `.vscode/mcp.json` |
| **OpenCode** | `AGENTS.md` | through AGENTS.md pointers | `.opencode/skills/`, `.claude/skills/`, `.agents/skills/` | `opencode.json` |
| **Kilo** | `AGENTS.md` | through AGENTS.md pointers | `.kilo/skills/`, `.agents/skills/` (`.claude/skills/` with compatibility on) | Kilo MCP settings |
| **Cline** | `AGENTS.md` | through AGENTS.md pointers | `.cline/skills/`, `.clinerules/skills/`, `.claude/skills/` | Cline MCP settings |

Notes:
- **Claude Code** reads `AGENTS.md` by itself only when there is no `CLAUDE.md`. Our `CLAUDE.md` contains `@AGENTS.md`, so it works on every version. Don't put project rules in `CLAUDE.md`.
- **Cline** only scans nested `AGENTS.md` files if there is one at the root. Ours is at the root.
- Don't add `.cursor/rules`, `.clinerules`, `.github/copilot-instructions.md`, etc. They would duplicate our rules and drift apart.

## Tool notes

### Antigravity (class reference tool)
- Rules in `.agents/rules/` **must** start with YAML frontmatter and a valid `trigger` (`always_on`, `model_decision`, `glob`, `manual`). Otherwise Antigravity ignores the file without warning. Antigravity only scans files directly inside `.agents/rules/`, not subfolders.
- Skills: `npx skills add <repo> --skill <name> -a universal -a claude-code`.

### Claude Code
- Check which instruction files are loaded with `/memory`. Run the check prompt above to confirm the skills.
- Firebase and Flutter also ship Claude Code plugins. Either use them, or the skills CLI + MCP from `mcp.md`, not both.

### Cursor · Codex · Copilot
- Nothing extra: `AGENTS.md` + `.agents/skills/` + their MCP file.
- In Cursor, check *Settings → Rules, Skills, Subagents* to see what's loaded.

### OpenCode · Kilo · Cline — with free / open-source models
These tools let you choose the **model provider**. To use open-source or free models:
1. Create an API key on **OpenRouter** (many models, some free) or **Groq** (fast open models).
2. In the tool, select OpenRouter or Groq as provider and paste the key in the tool's settings (never in a repo file).
3. Pick a model that supports **tool calling** (otherwise it can't edit files or use MCP).

Smaller models follow long instructions less reliably. Keep prompts short, point them at one spec at a time, and always run `flutter analyze` and `flutter test` yourself.

## Working loop (all tools)

```
spec (docs/specs) ─► prompt 03 ─► plan ─► you approve ─► tests + code ─► analyze/test ─► prompt 04 review ─► PR
```
