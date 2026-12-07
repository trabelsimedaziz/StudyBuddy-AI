# Prompt 03 — Implement a spec

> Use for each feature, in the order of docs/product/features.md § Build order.
> Replace `<spec>` with the file name, e.g. `auth-profile.md`.

```text
Implement docs/specs/<spec>.

Before writing code:
1. Read AGENTS.md, docs/architecture.md, the spec, and the rule files that
   AGENTS.md § 1 lists for the files you will touch.
2. Use the installed skills that match (Cubit/bloc, testing, mocktail, Firebase, routing).
   If a skill disagrees with our rules, follow our rules and tell me.
3. Give me a plan: files per layer (domain → data → presentation → core wiring)
   and the tests you will write. Wait for my approval.

Then:
4. Domain first, with its tests (red → green).
5. Data layer (Firebase), then Cubits with blocTest tests, then pages and widgets.
6. Register everything in core/di/injection.dart and add the routes.
7. Run dart format, flutter analyze and flutter test until clean.
8. Tick the acceptance criteria you met in the spec and list any that are not met, with the reason.

Rules: no packages added without asking, no data-model change, no code outside this spec.
```
