---
name: studybuddy-implement-spec
description: Implement or change a StudyBuddy feature from its spec in docs/specs/, step by step (read spec → plan by layer → tests first → implement → verify → tick acceptance criteria). Use when asked to build, extend or fix a feature of the StudyBuddy Flutter app (Auth, Subjects & Notes, AI study tools).
---

# Implement a StudyBuddy feature from its spec

The spec in `docs/specs/` is the contract. This skill is the procedure; the constraints live in `.agents/rules/` and `AGENTS.md`, and they win over anything here.

## 1. Find the spec

1. Open `docs/product/overview.md` and `docs/architecture.md`.
2. Find the feature's spec in `docs/specs/` (`auth-profile.md`, `subjects-notes.md`, `ai-study-tools.md`).
3. **No spec, or the request is not in it?** Stop. Propose a spec or a spec change using `docs/specs/_template.md`, and wait for the developer. Never invent a feature.
4. List the acceptance criteria (ACs) you are going to satisfy.

## 2. Plan by layer, then wait

Write the plan as a list of files to create or change, grouped in this order:

1. `domain/` — entities, abstract repository, one use case per action, validators (pure Dart: no Flutter, no Firebase).
2. `data/` — models (`fromMap`/`toMap`), repository implementation that throws a `Failure`.
3. `presentation/` — Cubit + state, pages, widgets.
4. `core/` — DI registration in `lib/core/di/injection.dart`, routes in `lib/core/router/`.
5. `test/` — the matching test file for each use case, Cubit and page.

Flag anything that needs approval first: a new package, a data-model or Firestore-rules change, deleting files, touching `android/` or `ios/`.

**Show the plan and wait for the developer's approval before writing code.**

## 3. Tests first

For each use case and Cubit:

1. Write the test (success path and `Failure` path; Cubit emits `[loading, success]` and `[loading, failure]`).
2. Run it and watch it fail: `flutter test test/features/<feature>/...`.
3. Implement the smallest code that makes it pass.

Pages: add a widget test for the loading, empty, error and success states the spec asks for.

## 4. Implement

- Work inward-out: domain → data → presentation → DI/router.
- Keep spec copy strings exactly as written in the spec (tests depend on them).
- AI features: read the model name from `lib/core/ai/ai_config.dart`; never type a model name.

## 5. Verify

Run, in this order, and fix until all three are clean:

```bash
dart format .
flutter analyze      # must report 0 issues
flutter test         # must be all green
```

If the feature needs a device check (Firebase, AI, layout), say so and ask the developer to run it on a phone or emulator.

## 6. Report and tick

1. Tick each AC that is met (`- [x]`) in the spec. Leave unchecked anything not verified.
2. Report: files changed per layer, ACs met, test count, and anything still open.
3. Commit only when the developer asks, with a Conventional Commit message per layer or concern (for example `feat(notes): add note editor Cubit`).
