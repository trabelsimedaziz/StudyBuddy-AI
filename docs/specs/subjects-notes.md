# Spec — F2 Subjects & notes

| Field | Value |
|---|---|
| ID | F2 |
| Status | Approved |
| Depends on | F1 |

## 1. Goal

Students keep notes organized by subject in one place, so revising starts from the right material instead of searching everywhere.

## 2. User stories

- As a user, I create subjects (name + color) and see them as a list.
- As a user, I open a subject and see its notes, newest first.
- As a user, I create, edit and delete notes.
- As a user, I rename or delete a subject.

## 3. Acceptance criteria

**Subjects (`/subjects`)**
- [ ] **AC1** — Given I have no subjects, I see an empty state with a *Create your first subject* button.
- [ ] **AC2** — When I create a subject with a name (1–40 chars, trimmed) and a color from a fixed palette of 8, it appears in the list immediately (live stream).
- [ ] **AC3** — Subjects are sorted by `createdAt` ascending, each tile shows its color and name.
- [ ] **AC4** — (Should) I can rename a subject from its tile menu.
- [ ] **AC5** — (Should) Deleting a subject asks "Delete <name> and its N notes?" and, when confirmed, removes the subject and all its notes.

**Notes (`/subjects/:subjectId`)**
- [ ] **AC6** — I see the subject's notes sorted by `updatedAt` descending; each tile shows title, the first 2 lines of content and the last-edited date.
- [ ] **AC7** — Given no notes, I see an empty state with a *New note* button.
- [ ] **AC8** — A floating action button opens the note editor.

**Note editor (`/subjects/:subjectId/notes/new` and `/:noteId`)**
- [ ] **AC9** — Title is required (1–80 chars); content up to 20 000 chars with a live counter.
- [ ] **AC10** — *Save* creates or updates the note (sets `updatedAt`) and returns to the list.
- [ ] **AC11** — Leaving with unsaved changes asks "Discard changes?".
- [ ] **AC12** — From an existing note, a *Study* button opens `/subjects/:subjectId/notes/:noteId/study` (F3).
- [ ] **AC13** — Deleting a note asks for confirmation and returns to the list.

## 4. UI

| Screen | Content | States |
|---|---|---|
| Subjects | app bar (profile icon), list of subject tiles, FAB *New subject* (bottom sheet: name + color) | loading · empty · error + retry · list |
| Subject notes | app bar with subject name + menu, list of note tiles, FAB *New note* | loading · empty · error + retry · list |
| Note editor | title field, multiline content field, counter, *Save*, *Delete* (edit only), *Study* (edit only) | idle · saving · error snackbar |

## 5. Data

- Entities: `Subject { id, name, colorValue, createdAt }`, `Note { id, subjectId, title, content, summary?, updatedAt }`
- Firestore: `users/{uid}/subjects/{subjectId}` and `.../notes/{noteId}` (see `docs/architecture.md` § 8)

## 6. Architecture slice

- domain: entities above; `SubjectsRepository` (`watchSubjects`, `createSubject`, `renameSubject`, `deleteSubject`, `countNotes` for the AC5 confirmation); `NotesRepository` (`watchNotes`, `getNote`, `createNote`, `updateNote`, `deleteNote`); one use case per method
- data: `SubjectModel`, `NoteModel`, `SubjectsRepositoryImpl`, `NotesRepositoryImpl` (both read the current uid from `FirebaseAuth`)
- presentation: `SubjectsCubit`, `NotesCubit`, `NoteEditorCubit` + pages
- core: routes, DI

## 7. Errors and edge cases

| Situation | Expected behavior |
|---|---|
| Duplicate subject name | Allowed (students may have two "TD" subjects) |
| Note opened by id that no longer exists | `NotFoundFailure` → "This note was deleted" + back to list |
| Offline | Firestore cache shows existing data; writes are queued by Firestore; show no error for queued writes |
| Deleting a subject with many notes | Delete notes in batches of up to 500, then the subject |

## 8. Tests required

- Use cases: create/rename/delete subject, create/update/delete note (success + failure), title validation.
- Cubits: `SubjectsCubit` stream → `[loading, success]` and error path; `NoteEditorCubit` save success / validation failure / repository failure.
- Widget: Subjects page empty state renders the create button.

## 9. Out of scope

Search (F2.7 is Could), tags, rich text / markdown, attachments, reordering, archiving.

## 10. Open questions

- None.
