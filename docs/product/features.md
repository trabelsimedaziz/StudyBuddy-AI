# StudyBuddy — Features

Priorities use MoSCoW: **Must** (v1 blocker), **Should** (v1 if time), **Could** (later).
Each feature has a full spec in `docs/specs/`. If this file and a spec disagree, **the spec wins**.

## F1 — Auth & profile → `docs/specs/auth-profile.md`

| ID | User story | Priority |
|---|---|---|
| F1.1 | As a visitor, I register with name, email and password | Must |
| F1.2 | As a user, I sign in with email and password | Must |
| F1.3 | As a user, I stay signed in when I reopen the app | Must |
| F1.4 | As a user, I sign out | Must |
| F1.5 | As a user, I receive a password-reset email | Should |
| F1.6 | As a user, I see and edit my display name on a profile screen | Should |

## F2 — Subjects & notes → `docs/specs/subjects-notes.md`

| ID | User story | Priority |
|---|---|---|
| F2.1 | As a user, I see my subjects as a list | Must |
| F2.2 | As a user, I create a subject with a name and a color | Must |
| F2.3 | As a user, I rename or delete a subject (deleting asks for confirmation) | Should |
| F2.4 | As a user, I see the notes of a subject, newest first | Must |
| F2.5 | As a user, I create and edit a note (title + content) | Must |
| F2.6 | As a user, I delete a note (with confirmation) | Must |
| F2.7 | As a user, I search notes by title inside a subject | Could |

## F3 — AI study tools → `docs/specs/ai-study-tools.md`

| ID | User story | Priority |
|---|---|---|
| F3.1 | As a user, I generate a short summary of a note, and it is saved | Must |
| F3.2 | As a user, I generate a 5-question multiple-choice quiz and see my score | Must |
| F3.3 | As a user, I generate 8 flashcards and flip through them | Should |
| F3.4 | As a user, I regenerate a summary after editing a note | Should |
| F3.5 | As a user, I save a flashcard deck to review later | Could |

## Screen map and routes

| Screen | Route | Feature |
|---|---|---|
| Splash (waits for the first auth event) | `/splash` | F1 |
| Login | `/login` | F1 |
| Register | `/register` | F1 |
| Forgot password | `/forgot-password` | F1 |
| Subjects (home) | `/subjects` | F2 |
| Subject notes | `/subjects/:subjectId` | F2 |
| Note editor (new / edit) | `/subjects/:subjectId/notes/new` · `/subjects/:subjectId/notes/:noteId` | F2 |
| Study hub (summary · quiz · flashcards) | `/subjects/:subjectId/notes/:noteId/study` | F3 |
| Profile | `/profile` | F1 |

Router rule: until the auth state is known the app shows `/splash`; a signed-out user is redirected to `/login`; a signed-in user who opens `/login` or `/forgot-password` is redirected to `/subjects`. `/register` sends the user to `/subjects` itself once the profile is written. Details: `docs/architecture.md` § 7.

## Build order

1. F1 (auth gates everything)
2. F2.1 → F2.6
3. F3.1 → F3.2 → F3.3
4. Should / Could items
