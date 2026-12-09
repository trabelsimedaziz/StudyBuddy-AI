# Spec — F3 AI study tools

| Field | Value |
|---|---|
| ID | F3 |
| Status | Approved |
| Depends on | F2 (needs an existing note) |

## 1. Goal

Turn a passive note into active revision: a short summary to re-read, a quiz to test understanding and flashcards to memorize, all generated from the student's own note.

## 2. User stories

- As a user, I generate a summary of a note, and it stays saved on the note.
- As a user, I generate a 5-question quiz, answer it and see my score with explanations.
- As a user, I generate 8 flashcards and flip through them.

## 3. Acceptance criteria

**Study hub (`/subjects/:subjectId/notes/:noteId/study`)**
- [x] **AC1** — The hub shows the note title and 3 tabs: *Summary*, *Quiz*, *Flashcards*. Nothing is generated automatically: each tab has a *Generate* button.
- [x] **AC2** — Given the note content is shorter than 200 characters (untrimmed `content.length`, counted like the note editor's counter, so spaces and line breaks count), the *Generate* buttons are disabled with the hint "Write at least 200 characters to use AI tools".

**Summary (F3.1, F3.4)**
- [x] **AC3** — When I tap *Generate summary*, I see a loading state, then a summary of 3–6 bullet points in the note's language, which is saved to `summary` and `summaryUpdatedAt`.
- [x] **AC4** — Given a saved summary exists, it is shown immediately when I open the tab, with its date and a *Regenerate* button.
- [x] **AC5** — Given the note was edited after the summary (`updatedAt > summaryUpdatedAt`), I see "Your note changed since this summary".

**Quiz (F3.2)**
- [x] **AC6** — When I tap *Generate quiz*, I get exactly 5 multiple-choice questions, each with 4 options and exactly 1 correct answer.
- [x] **AC7** — I answer one question at a time. After answering I see right/wrong and a one-sentence explanation.
- [x] **AC8** — At the end I see my score (x/5) and can *Retry same quiz* or *New quiz*.

**Flashcards (F3.3)** — Should
- [x] **AC9** — When I tap *Generate flashcards*, I get 8 cards (front: question or term, back: answer, ≤ 30 words). A back longer than 30 words is cut to its first 30 words followed by "…"; it does not fail the whole set with the AC11 error.
- [x] **AC10** — Tapping a card flips it; swiping moves to the next; a counter shows `3 / 8`.

**All tools**
- [x] **AC11** — If generation fails or the response is not valid, I see "AI couldn't generate this. Try again." with a *Retry* button, and the app never crashes.
- [x] **AC12** — Only the note's title and content are sent to the model.

## 4. UI

| Screen | Content | States |
|---|---|---|
| Study hub | title, 3 tabs | per tab: idle (Generate button) · loading · error + retry · result |
| Summary tab | bullet list, date, Regenerate, "note changed" banner | — |
| Quiz tab | question card, 4 option buttons, feedback, progress `2 / 5`, score screen | — |
| Flashcards tab | flip card, counter, previous/next | — |

## 5. Data

- Entities: `QuizQuestion { question, options (4), correctIndex, explanation }`, `Flashcard { front, back }`
- Summary is stored on the note (`summary`, `summaryUpdatedAt`). Quiz and flashcards are **not stored** in v1.
- Structured output (JSON) for quiz and flashcards. Example quiz schema:

```dart
final quizSchema = Schema.object(properties: {
  'questions': Schema.array(
    items: Schema.object(properties: {
      'question': Schema.string(),
      'options': Schema.array(items: Schema.string()),
      'correctIndex': Schema.integer(),
      'explanation': Schema.string(),
    }),
  ),
});
```

> Check the exact `Schema` API in the current `firebase_ai` docs (Firebase MCP / Developer Knowledge MCP / Firebase skill) before coding. Then validate the parsed JSON in the repository: 5 questions, 4 options each, `0 ≤ correctIndex ≤ 3`. Otherwise throw `AiFailure`.

## 6. Architecture slice

- core: `lib/core/ai/ai_config.dart` → `const String geminiModelName = 'gemini-4-hydrogen';` (taken from the Firebase AI Logic models page), `minNoteCharsForAi = 200`, `quizQuestionCount = 5`, `flashcardCount = 8`
- domain: `QuizQuestion`, `Flashcard`; `StudyAiRepository` (`summarize(Note)`, `generateQuiz(Note)`, `generateFlashcards(Note)`); use cases `SummarizeNote` (also saves via a new `NotesRepository.updateSummary(noteId, subjectId, summary)` added by this spec), `GenerateQuiz`, `GenerateFlashcards`
- data: `StudyAiRepositoryImpl` using `FirebaseAI.googleAI().generativeModel(...)`; prompt strings kept as `const` in the data layer
- presentation: `SummaryCubit`, `QuizCubit` (holds current index, answers, score), `FlashcardsCubit`; `StudyHubPage` + 3 tab widgets
- main.dart: activate **App Check** before using AI (debug provider in development)

## 7. Errors and edge cases

| Situation | Expected behavior |
|---|---|
| App Check not configured | Calls fail → error state; README explains how to register the debug token |
| Quota exceeded / model unavailable | `AiFailure("AI is busy right now. Try again later.")` |
| Malformed JSON or wrong item count | `AiFailure`; never show partial quiz |
| Note in French or Arabic | Output in the same language as the note (say so in the prompt) |
| User leaves the tab during generation | Cubit is closed; no emit after close |

## 8. Tests required

- Use cases: success + `AiFailure` for each (mock `StudyAiRepository`); `SummarizeNote` also verifies the summary is saved.
- Parsing: a pure-Dart test that valid JSON → 5 `QuizQuestion`s and invalid JSON → `AiFailure`.
- Cubits: `QuizCubit` scoring (answer right/wrong, final score), `SummaryCubit` `[loading, success]` / `[loading, failure]`.
- Widget: Summary tab shows the disabled hint for a short note.

## 9. Out of scope

AI tutor chat, open-source models via OpenRouter / Groq (v2), saving quizzes, spaced repetition, image/PDF input, streaming responses.

## 10. Open questions

- Teacher to confirm the Gemini model to put in `ai_config.dart` at the start of the AI session (models are retired often).
