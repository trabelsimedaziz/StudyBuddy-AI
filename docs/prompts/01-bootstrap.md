# Prompt 01 — Bootstrap the project

> Use once, in a freshly created Flutter project that already has this kit's files (AGENTS.md, CLAUDE.md, .agents/, docs/).
> Prerequisite: `flutterfire configure` has been run, or tell the agent to stop before Firebase steps.

```text
Read AGENTS.md, docs/product/overview.md and docs/architecture.md.

Goal: prepare the empty skeleton of StudyBuddy. No feature code yet.

1. Propose the `flutter pub add` commands for the packages in docs/architecture.md § 9.
   Wait for my OK before running them.
2. Create the core/ skeleton exactly as in docs/architecture.md § 2:
   ai/ai_config.dart (model constant left as a TODO for me), di/injection.dart,
   error/failure.dart, router/app_router.dart (placeholder routes), theme/app_theme.dart.
3. Update main.dart and app.dart: Firebase.initializeApp, initDependencies, MaterialApp.router.
4. Create empty feature folders: auth, subjects, notes, study_tools, each with domain/data/presentation.
5. Run dart format, flutter analyze and flutter test. Fix until clean.

Stop after step 5 and give me: the file tree you created, the analyze result,
and anything you were unsure about. Do not implement any spec.
```
