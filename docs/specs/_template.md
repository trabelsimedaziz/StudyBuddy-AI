# Spec — <Feature name>

> A spec says **what** and **why**, plus how we'll know it works. It is not a prompt, not a rule and not code.
> Agents implement specs. They don't change them silently. If something is unclear, they ask.

| Field | Value |
|---|---|
| ID | F? |
| Status | Draft · Approved · In progress · Done |
| Owner | <your name> |
| Depends on | F? (or none) |

## 1. Goal

One or two sentences: the user problem this solves.

## 2. User stories

- As a <user>, I <action> so that <benefit>.

## 3. Acceptance criteria

Write them so a test can check them. Tick each box when done.

- [ ] **AC1** — Given <context>, when <action>, then <observable result>.
- [ ] **AC2** — ...

## 4. UI

| Screen / route | Content | States (loading · empty · error · success) |
|---|---|---|

Link your Figma or wireframe here if you have one.

## 5. Data

- Entities (domain) and their fields
- Firestore paths read / written (must match `docs/architecture.md` § 8)

## 6. Architecture slice

Files to create, per layer:

- domain: ...
- data: ...
- presentation: ...
- core (DI / router changes): ...

## 7. Errors and edge cases

| Situation | Expected behavior |
|---|---|

## 8. Tests required

- Use cases: ...
- Cubits: ...
- Widgets: ...

## 9. Out of scope

What this spec explicitly does **not** cover.

## 10. Open questions

Questions for the developer or teacher. The agent must not answer them by guessing.
