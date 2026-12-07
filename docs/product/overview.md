# StudyBuddy — Product overview

## One sentence

StudyBuddy lets a student keep their course notes organized by subject and turn any note into a summary, a quiz or flashcards with one tap.

## Problem

Students collect notes everywhere (paper, photos, chats) and revise by re-reading, which is slow and passive. They need one place for notes and a fast way to **test themselves** on them.

## Users

| Persona | Need |
|---|---|
| **University student** (primary) | Store notes per subject, revise before exams, test themselves quickly |
| **The developer (you)** | A realistic app to practice Flutter, Clean Architecture, Firebase and AI-assisted development |

## MVP scope (v1)

| # | Feature | Spec |
|---|---|---|
| F1 | Auth & profile — register, sign in, sign out, reset password, edit display name | `docs/specs/auth-profile.md` |
| F2 | Subjects & notes — create, list, edit, delete subjects and their notes | `docs/specs/subjects-notes.md` |
| F3 | AI study tools — summarize a note, generate a quiz, generate flashcards | `docs/specs/ai-study-tools.md` |

Feature details and screens: `docs/product/features.md`.

## Out of scope for v1

- AI tutor chat (open-source LLMs via OpenRouter / Groq) — candidate for v2
- Sharing notes between students, groups, comments
- Images, PDFs or voice notes as input (text only in v1)
- Offline-first sync beyond Firestore's default cache
- Web and desktop builds (the app must still not break if built for web)
- Social login (Google, Apple), account deletion
- Push notifications, streaks, gamification

If a request falls here, the agent must say so and stop. It doesn't build it.

## Success criteria (v1)

- A new user can register, create a subject, add a note and get a quiz on it in **under 3 minutes**.
- Every screen handles loading, empty, error and success states.
- `flutter analyze` is clean and every use case and Cubit has passing tests.

## Tech stack

| Concern | Choice |
|---|---|
| UI | Flutter (Material 3) |
| Architecture | Lite Clean Architecture, feature-first (`docs/architecture.md`) |
| State | Cubit (`flutter_bloc`) + `equatable` |
| DI / routing | `get_it` / `go_router` |
| Backend | Firebase Auth, Cloud Firestore |
| AI | Firebase AI Logic (`firebase_ai`) with Gemini, protected by App Check |
| Tests | `flutter_test`, `bloc_test`, `mocktail` |

## Glossary

- **Subject** — a course or topic (e.g. "Networks", "Algebra"). Owns notes.
- **Note** — a title and a text body written by the student, inside one subject.
- **Summary** — AI-generated short version of a note, saved on the note.
- **Quiz** — 5 AI-generated multiple-choice questions about one note, not saved in v1.
- **Flashcard deck** — 8 AI-generated question/answer cards about one note, not saved in v1.
