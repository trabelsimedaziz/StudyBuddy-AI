/// Gemini model configuration. The model name lives ONLY here.
///
/// Taken from the Firebase AI Logic "models" page (not guessed, not copied
/// from a skill example). Not yet teacher-confirmed or device-tested: see
/// STUDYBUDDY_TOMORROW.md. Re-check that page before changing it.
const String geminiModelName = 'gemini-4-hydrogen';

/// Input and output limits for AI study tools (see docs/specs/ai-study-tools.md).
const int maxNoteCharsForAi = 20000;

/// AI tools are disabled below this many characters of content (F3 AC2).
/// Counted like the note editor's counter: `content.length`, untrimmed.
const int minNoteCharsForAi = 200;
const int quizQuestionCount = 5;
const int flashcardCount = 8;

/// Longest flashcard back, in words (F3 AC9). Longer backs are capped.
const int flashcardBackMaxWords = 30;
