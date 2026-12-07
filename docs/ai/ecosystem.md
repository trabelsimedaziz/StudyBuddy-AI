# The AI-assisted ecosystem — what goes where

Most confusion comes from mixing up five different things. They are **layers**, not alternatives.

## 1. The five layers

| Layer | Question it answers | Where it lives | Loaded when | Written by |
|---|---|---|---|---|
| **Spec** | *What* are we building and how do we know it works? | `docs/specs/*.md` | When the task is about that feature | You (agent may draft) |
| **Instructions** (AGENTS.md) | What must every agent always know about this repo? | `AGENTS.md` (+ `CLAUDE.md` bridge) | Every session, automatically | You |
| **Rules** | Which constraints apply to *these files*? | `.agents/rules/*.md` | When a file pattern or topic matches | You |
| **Skills** | *How* do I do this kind of task well? (a recipe) | `.agents/skills/<name>/SKILL.md` (+ `.claude/skills/`) | On demand, when the task matches the skill's description | Installed from skills.sh, **not edited** |
| **MCP servers** | Which live *tools and data* can the agent use? | tool's MCP config file (see `mcp.md`) | Agent calls them while working | Dart, Firebase, Google teams |

And one more, which is not context but an action:

| **Prompts** | *What do I ask right now?* | `docs/prompts/*.md` | When you paste one | You |

## 2. "Where does this sentence go?"

```
Is it about WHAT the app does for the user?              → spec
Is it true for the whole repo, for every task?           → AGENTS.md (keep it short)
Is it a constraint for some files or one topic only?     → .agents/rules/<topic>.md
Is it a reusable HOW-TO that works in any Flutter repo?  → a skill (install one, don't write it)
Does the agent need to run a tool or read live data?     → an MCP server
Is it what I want done right now?                        → a prompt
```

### Examples

| Sentence | Goes in |
|---|---|
| "A quiz has exactly 5 questions with 4 options." | spec (F3) |
| "Run `flutter analyze` before saying you're done." | AGENTS.md |
| "Domain files must not import Firebase." | rule `architecture.md` |
| "How to write a `blocTest`." | skill (e.g. a bloc/testing skill from skills.sh) |
| "Look up the current `firebase_ai` API." | MCP (Firebase / Developer Knowledge) |
| "Implement docs/specs/auth-profile.md." | prompt 03 |

## 3. Why specs are not prompts

A **prompt** disappears after the chat. A **spec** stays in Git, is reviewed like code, and is what the agent is checked against (acceptance criteria). Rules and skills tell the agent *how* to work; only the spec says *what done means*.

## 4. One kit, every tool

The same files work in every agent because we only use the shared standards:

| File / folder | Antigravity | Claude Code | Cursor | Codex | Copilot | OpenCode | Kilo | Cline |
|---|---|---|---|---|---|---|---|---|
| `AGENTS.md` | ✅ | ✅ via `CLAUDE.md` import | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `.agents/rules/*.md` | ✅ auto | via AGENTS.md pointer | via pointer | via pointer | via pointer | via pointer | via pointer | via pointer |
| `.agents/skills/` | ✅ | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ |
| `.claude/skills/` (mirror) | — | ✅ | ✅ | — | ✅ | ✅ | ✅ (compat on) | ✅ |
| `docs/specs`, `docs/prompts` | read on request in every tool |||||||

- **Rules:** only Antigravity auto-loads `.agents/rules/`. Every other agent finds them because AGENTS.md § 1 tells it *which file to read when*. One source of truth, no copies in `.cursor/rules`, `.clinerules`, etc.
- **Skills:** installing with `-a universal -a claude-code` puts one copy in `.agents/skills/` and links it into `.claude/skills/`, so all eight tools see the same skills (see `skills-catalog.md`).
- **MCP:** each tool has its own config file. That is the only per-tool setup (see `mcp.md`).

## 5. Models vs tools (OpenRouter is not an IDE)

- **Agent tool / IDE** = the program that reads files, runs commands, edits code: Antigravity, Claude Code, Cursor, Codex, Copilot, OpenCode, Kilo, Cline.
- **Model** = the LLM that thinks: Gemini, Claude, GPT, open-source models…
- **Gateway** = a service that sells access to many models through one API key: **OpenRouter**, **Groq**.

OpenCode, Kilo and Cline let you plug in a gateway like OpenRouter or Groq to use free or open-source models. The kit doesn't change: the same AGENTS.md, rules, skills and specs steer any model. Weaker models simply need the spec and rules even more.

## 6. Keep the context lean

- AGENTS.md: about 100 lines, pointers instead of essays.
- Rules: one topic each, `glob` or `model_decision`, not `always_on`.
- Skills: install only the ones you'll use (each skill's description is shown to the agent all the time).
- If the agent ignores something, first check that it is in the right layer, not that it's written louder.
