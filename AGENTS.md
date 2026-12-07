# StudyBuddy — instructions for AI coding agents

StudyBuddy is a Flutter mobile app that helps students organize course notes by subject and study them with AI (summaries, quizzes, flashcards). Backend: Firebase (Auth, Firestore, AI Logic with Gemini).

This file is the **single source of truth** for every agent (Antigravity, Claude Code, Cursor, Codex, Copilot, OpenCode, Kilo, Cline). Keep it short. Details live in the files it points to.

## 1. Read before you code

| When | Read |
|---|---|
| Any task | `docs/product/overview.md` (what we build, what we don't) |
| Any code change | `docs/architecture.md` (layers, folders, data model) |
| Working on a feature | Its spec in `docs/specs/` — the spec is the contract |
| Editing `lib/**/*.dart` | `.agents/rules/architecture.md` |
| Editing a Cubit, state, page or widget | `.agents/rules/state-management.md` |
| Editing `test/**` | `.agents/rules/testing.md` |
| Touching Firebase Auth, Firestore or AI Logic | `.agents/rules/firebase.md` |

Antigravity loads `.agents/rules/` automatically. Every other agent: open the rule file yourself when the row above matches.

## 2. Workflow (spec-driven)

1. **Spec first.** No spec in `docs/specs/` → stop and propose one using `docs/specs/_template.md`. Never invent features that aren't in a spec.
2. **Plan.** List the files you will create or change, layer by layer. Wait for the developer's approval.
3. **Tests first** for domain and Cubit logic, then implement until green.
4. **Verify:** `dart format .` → `flutter analyze` (zero issues) → `flutter test` (all green).
5. **Report:** what changed, which acceptance criteria are met, anything left open. Tick the criteria in the spec.

## 3. Commands

```bash
flutter pub get
dart format .
flutter analyze
flutter test
flutter run
```

Add packages only with `flutter pub add <name>` and only after the developer agrees.

## 4. Architecture in 10 lines (Lite Clean + Cubit)

```
lib/
  main.dart · app.dart
  core/        di/ (get_it) · router/ (go_router) · error/ (Failure) · ai/ (model config)
  features/<feature>/
    domain/        entities · repositories (abstract) · usecases (one per action)
    data/          models (fromMap/toMap) · repositories (impl, talks to Firebase)
    presentation/  cubit · pages · widgets
```

- Dependencies point inward: presentation → domain ← data. **Domain imports no Flutter and no Firebase.**
- Cubit by default. Bloc (events) only if a spec asks for event tracing.
- Repositories throw a `Failure`; Cubits catch it and emit an error state.

## 5. Skills

Skills are installed by the developer from skills.sh into `.agents/skills/` (and mirrored into `.claude/skills/` for Claude Code and Cline). Use a skill when its description matches the task.

- **Never edit an installed skill.** If a skill disagrees with this repo, **our rules win** (for example: our domain layer is mandatory even when a skill calls it optional).

## 6. Boundaries

- Ask before: adding a package, changing Firestore security rules, changing the data model, deleting files, or touching `android/` / `ios/` native config.
- Never commit secrets or API keys. Never print user data to logs.
- Never hardcode a Gemini model name from memory: it lives in `lib/core/ai/ai_config.dart` and is checked against the Firebase AI Logic models page.
- No `print()` in app code. No `dynamic` unless unavoidable. No business logic in widgets.
- Don't use `setState` for feature state (it's fine for purely visual state like a password-visibility toggle).

## 7. Definition of done

- [ ] Every acceptance criterion in the spec is met and ticked
- [ ] `flutter analyze` reports 0 issues
- [ ] Tests exist for each use case and Cubit, and they pass
- [ ] UI handles loading, empty, error and success states
- [ ] No layer violation (domain is pure Dart)
