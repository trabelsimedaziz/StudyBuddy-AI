import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';

// Repositories.
class MockStudyAiRepository extends Mock implements StudyAiRepository {}

class MockNotesRepository extends Mock implements NotesRepository {}

// Use cases.
class MockSummarizeNote extends Mock implements SummarizeNote {}

class MockGenerateQuiz extends Mock implements GenerateQuiz {}

class MockGenerateFlashcards extends Mock implements GenerateFlashcards {}

// Cubits.
class MockStudyHubCubit extends MockCubit<StudyHubState>
    implements StudyHubCubit {}

class MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

class MockQuizCubit extends MockCubit<QuizState> implements QuizCubit {}

class MockFlashcardsCubit extends MockCubit<FlashcardsState>
    implements FlashcardsCubit {}

// Fixtures.

/// Exactly the 200-character minimum (AC2).
final Note longNote = Note(
  id: 'n1',
  subjectId: 's1',
  title: 'TCP',
  content: 'a' * 200,
  updatedAt: DateTime.utc(2026, 12, 1),
);

/// One character short of the minimum (AC2).
final Note shortNote = Note(
  id: 'n1',
  subjectId: 's1',
  title: 'TCP',
  content: 'a' * 199,
  updatedAt: DateTime.utc(2026, 12, 1),
);

/// Five questions; question i has its correct answer at option i % 4.
List<QuizQuestion> fiveQuestions() => [
  for (var i = 0; i < 5; i++)
    QuizQuestion(
      question: 'Question ${i + 1}?',
      options: [for (var o = 0; o < 4; o++) 'Q${i + 1} option ${o + 1}'],
      correctIndex: i % 4,
      explanation: 'Because of reason ${i + 1}.',
    ),
];

List<Flashcard> eightCards() => [
  for (var i = 0; i < 8; i++)
    Flashcard(front: 'Front ${i + 1}', back: 'Back ${i + 1}'),
];
