/// Gemini model configuration. The model name lives ONLY here.
///
/// TODO(developer): set the model name from the Firebase AI Logic "models"
/// page before the AI feature is implemented. Do not copy it from memory
/// or from a skill example.
const String geminiModelName = 'TODO_SET_FROM_FIREBASE_AI_LOGIC_MODELS_PAGE';

/// Input and output limits for AI study tools (see docs/specs/ai-study-tools.md).
const int maxNoteCharsForAi = 20000;

/// AI tools are disabled below this many characters of content (F3 AC2).
/// Counted like the note editor's counter: `content.length`, untrimmed.
const int minNoteCharsForAi = 200;
const int quizQuestionCount = 5;
const int flashcardCount = 8;

/// Longest flashcard back, in words (F3 AC9). Longer backs are capped.
const int flashcardBackMaxWords = 30;
