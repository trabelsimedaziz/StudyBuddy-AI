# Skills catalog (skills.sh) — choices to pick from

> **Status: to be decided by the teacher.** Nothing here is installed yet.
> Tick the skills you keep, delete the rest, then publish the final install commands to students.
> Skills are installed **unedited**. Conflicts with our architecture are settled in `.agents/rules/`, never by editing a skill.

## How to install (any tool)

```bash
# list what a repo offers before installing
npx skills add <owner/repo> --list

# install chosen skills for every agent at once:
#   universal   → .agents/skills/  (Antigravity, Codex, Cursor, Copilot, OpenCode, Kilo)
#   claude-code → .claude/skills/  (Claude Code, Cline; also read by Cursor, Copilot, OpenCode)
npx skills add <owner/repo> --skill <skill-name> -a universal -a claude-code
```

- By default the CLI keeps one copy in `.agents/skills/` and **symlinks** it into the other agent folders. On Windows without Developer Mode, symlinks can fail: add `--copy`.
- Commit `.agents/skills/`, `.claude/skills/` and `skills-lock.json`. A classmate restores the same set from the lockfile with the CLI's install-from-lock command (`npx skills --help`).
- Update later with `npx skills update`.

## A. Official — Flutter & Dart teams

| ✔ | Repo | Skill (examples, run `--list` for all) | Use it for | Note |
|---|---|---|---|---|
| ☐ | `flutter/agent-plugins` | `flutter-setup-declarative-routing` | go_router setup | Official Flutter docs point here (older posts say `flutter/skills`) |
| ☐ | `flutter/agent-plugins` | `flutter-add-widget-test` | widget tests | |
| ☐ | `flutter/agent-plugins` | `flutter-fix-layout-issues` | overflow / constraint errors | |
| ☐ | `dart-lang/skills` | `dart-run-static-analysis` | analyze & fix | |
| ☐ | `dart-lang/skills` | `dart-use-pattern-matching` | modern Dart (sealed `Failure`, switch) | |

## B. Official — Firebase team

| ✔ | Repo | Skill (examples) | Use it for | Note |
|---|---|---|---|---|
| ☐ | `firebase/agent-skills` | `firebase-basics` | project setup, CLI | Firebase docs: `npx skills add firebase/agent-skills` |
| ☐ | `firebase/agent-skills` | `firebase-ai-logic` | Gemini via Firebase AI Logic | Check it covers Flutter. Some AI Logic skills are web-focused |
| ☐ | `firebase/agent-skills` | Auth / Firestore skills (see `--list`) | Auth + Firestore | |

## C. Community — Flutter architecture & testing (`evanca/flutter-ai-rules`)

| ✔ | Skill | Use it for | Conflict to watch |
|---|---|---|---|
| ☐ | `bloc` | Cubit / Bloc patterns | It also covers Bloc events. Our rule says Cubit-first |
| ☐ | `architecture-feature-first` | feature-first folders | It may call the domain layer optional. **Our rule makes it mandatory** |
| ☐ | `testing` | test structure | |
| ☐ | `mocktail` | mocks | |
| ☐ | `effective-dart` | style & naming | |
| ☐ | `flutter-errors` | common Flutter errors | |
| ☐ | `firebase-auth` · `firebase-cloud-firestore` · `firebase-ai` | Firebase from Flutter | `firebase-ai` example model may be outdated. **Our rule: model only in `ai_config.dart`** |
| ✘ | `riverpod` | — | Exclude: we use Cubit |
| ✘ | `patrol-e2e-testing` | — | Out of scope for v1 |

## D. Process skills (workflow discipline) — `obra/superpowers`

| ✔ | Skill | Use it for | Note |
|---|---|---|---|
| ☐ | `writing-plans` | turn a spec into a step-by-step plan | Fits prompt 03 step 3 |
| ☐ | `test-driven-development` | red → green → refactor | Strict: may delete code written before tests |
| ☐ | `systematic-debugging` | root cause before fixing | |
| ☐ | `requesting-code-review` | review before merge | Overlaps with prompt 04 |
| ☐ | `brainstorming` | shaping a new feature idea | Fits prompt 02 |

These are generic (not Flutter) and opinionated. Pick 2–3 at most, or students get lost.

## Suggested shortlist (only a suggestion)

Around 10 skills is enough: the 3–5 official Flutter/Dart ones, 1–2 Firebase, `bloc` + `testing` + `mocktail`, and at most 2 process skills. Each installed skill's description is shown to the agent all the time, so more skills mean more noise.

## Before you publish the list

- [ ] Run `--list` on each repo: skill names change between versions.
- [ ] Open each chosen `SKILL.md` once and note conflicts with `.agents/rules/`.
- [ ] Add any new conflict to the matching rule ("If a skill says X, we do Y").
