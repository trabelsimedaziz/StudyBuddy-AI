# Spec — F1 Auth & profile

| Field | Value |
|---|---|
| ID | F1 |
| Status | Approved |
| Depends on | none |

## 1. Goal

Each student has a private account so their subjects and notes are theirs only, and the app opens straight to their content when they come back.

## 2. User stories

- As a visitor, I register with my name, email and password.
- As a user, I sign in, stay signed in across restarts, and sign out.
- As a user who forgot my password, I get a reset email.
- As a user, I see my profile and change my display name.

## 3. Acceptance criteria

**Register (`/register`)**
- [ ] **AC1** — Given valid name (2–40 chars), email and password (≥ 8 chars) and matching confirmation, when I tap *Create account*, then an account is created, `users/{uid}` is written with `displayName`, `email`, `createdAt`, and I land on `/subjects`.
- [ ] **AC2** — Given an email already in use, when I submit, then I see "This email is already used" and stay on the page.
- [ ] **AC3** — Given an invalid field, when I submit, then the field shows its error and no network call is made.

**Sign in (`/login`)**
- [ ] **AC4** — Given correct credentials, when I tap *Sign in*, then I land on `/subjects`.
- [ ] **AC5** — Given wrong credentials, then I see "Wrong email or password" (never which one is wrong).
- [ ] **AC6** — While signing in, the button shows a progress indicator and is disabled.

**Session**
- [ ] **AC7** — Given I was signed in, when I restart the app, then I open on `/subjects` without seeing `/login`.
- [ ] **AC8** — Given I'm signed out, when I open any protected route, then I'm redirected to `/login`.

**Forgot password (`/forgot-password`)** — Should
- [ ] **AC9** — Given an email, when I tap *Send link*, then I see "If an account exists, a reset email was sent" (same message whether or not it exists).

**Profile (`/profile`)** — Should
- [ ] **AC10** — I see my display name and email (email is read-only).
- [ ] **AC11** — When I save a new display name (2–40 chars), it updates in Firestore and on screen.
- [ ] **AC12** — When I tap *Sign out*, I land on `/login` and the back button doesn't return to protected screens.

## 4. UI

| Screen | Content | States |
|---|---|---|
| Login | email, password (show/hide), *Sign in*, links to Register and Forgot password | idle · loading · error snackbar |
| Register | name, email, password, confirm, *Create account* | idle · loading · field errors · error snackbar |
| Forgot password | email, *Send link* | idle · loading · sent message |
| Profile | avatar initial, name (editable), email, *Save*, *Sign out* | loading · error · saved snackbar |

## 5. Data

- Entity `AppUser { id, email, displayName }`
- Firestore: `users/{uid}` (write on register, read/update on profile)

## 6. Architecture slice

- domain: `AppUser`; `AuthRepository` (`authStateChanges`, `signIn`, `register`, `signOut`, `sendPasswordReset`, `updateDisplayName`, `currentUser`); use cases `SignIn`, `Register`, `SignOut`, `SendPasswordReset`, `UpdateDisplayName`, `WatchAuthState`
- data: `AppUserModel`, `AuthRepositoryImpl` (FirebaseAuth + Firestore `users/{uid}`)
- presentation: `LoginCubit`, `RegisterCubit`, `ForgotPasswordCubit`, `ProfileCubit` + their pages
- core: router `redirect` + `refreshListenable` on auth state; DI registrations

## 7. Errors and edge cases

| Situation | Expected behavior |
|---|---|
| No network | "No connection. Try again." |
| `too-many-requests` | "Too many attempts. Wait a moment." |
| Register succeeds but Firestore write fails | Retry once; if it still fails, sign out and show an error (no half-created profile) |
| Email with spaces / uppercase | Trim and lowercase before sending |

## 8. Tests required

- Use cases: each one, success + failure (mock `AuthRepository`).
- Cubits: `LoginCubit` emits `[loading, success]` and `[loading, failure]`; same for `RegisterCubit`.
- Validation: name, email, password rules (pure Dart).
- Widget: Login page shows a progress indicator in loading state.

## 9. Out of scope

Google/Apple sign-in, email verification gate, account deletion, profile photo upload.

## 10. Open questions

- None.
