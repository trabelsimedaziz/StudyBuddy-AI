# StudyBuddy

A Flutter + Firebase app that lets students organize notes by subject and study them with AI: summaries, quizzes and flashcards.

This repository is also a **ready-to-use AI-assisted development kit**: the same files steer Antigravity, Claude Code, Cursor, Codex, Copilot, OpenCode, Kilo and Cline.

## Start here

| I want to… | Open |
|---|---|
| Understand the app | `docs/product/overview.md` → `docs/product/features.md` |
| Understand the code structure | `docs/architecture.md` |
| See what to build, feature by feature | `docs/specs/` |
| Understand spec vs rules vs skills vs MCP | `docs/ai/ecosystem.md` ← **read this first if you're lost** |
| Set up my AI tool | `docs/ai/tool-setup.md` |
| Connect MCP servers | `docs/ai/mcp.md` |
| Install skills | `docs/ai/skills-catalog.md` |
| Know what to type to the agent | `docs/prompts/` |

## Repository map (AI kit)

```
AGENTS.md                  ← always loaded by every agent: the project's instructions
CLAUDE.md                  ← one line: @AGENTS.md (bridge for Claude Code)
.agents/
  rules/                   ← constraints per topic (architecture, state, testing, firebase)
  skills/                  ← installed from skills.sh (not hand-written)
.claude/skills/            ← same skills, linked for Claude Code and Cline
docs/
  product/                 ← overview + features (the "why" and "what")
  architecture.md          ← Lite Clean + Cubit, folders, data model
  specs/                   ← one spec per feature + _template.md (the contract)
  prompts/                 ← 01 bootstrap · 02 write spec · 03 implement · 04 review
  ai/                      ← how the AI ecosystem works and how to set up each tool
```

## Quick start

```bash
git clone <repo-url> && cd studybuddy
flutter pub get
flutterfire configure            # connects your own Firebase project
# install the skills listed by your teacher (docs/ai/skills-catalog.md)
# configure MCP for your tool (docs/ai/mcp.md)
flutter analyze && flutter test
```

Then open your agent at the project root, run the check prompt from `docs/ai/tool-setup.md`, and follow the loop:

```
spec ─► prompt 03 (plan) ─► approve ─► tests + code ─► analyze/test ─► prompt 04 (review) ─► PR
```

## Firebase AI Logic: App Check

The AI features need **App Check**. In development, use the debug provider and register the debug token printed in your logs in the Firebase console (*App Check → Apps → Manage debug tokens*). Without it, AI calls fail.

## Ground rules

1. No code without a spec. Your own idea? Use prompt 02 first.
2. The agent proposes, you approve. You are responsible for every line you push.
3. `flutter analyze` clean and `flutter test` green before every PR.
