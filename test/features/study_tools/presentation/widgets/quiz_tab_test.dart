import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/quiz_tab.dart';

import '../../../../helpers/f3_mocks.dart';

void main() {
  late MockQuizCubit cubit;
  late List<QuizQuestion> questions;

  setUp(() {
    cubit = MockQuizCubit();
    questions = fiveQuestions();
    when(() => cubit.generate()).thenAnswer((_) async {});
    when(() => cubit.newQuiz()).thenAnswer((_) async {});
  });

  Future<void> pumpTab(
    WidgetTester tester, {
    required QuizState state,
    Note? note,
  }) async {
    whenListen(cubit, const Stream<QuizState>.empty(), initialState: state);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<QuizCubit>.value(
            value: cubit,
            child: QuizTab(note: note ?? longNote),
          ),
        ),
      ),
    );
  }

  QuizState playing({int index = 0, List<int> answers = const []}) => QuizState(
    status: QuizStatus.inProgress,
    questions: questions,
    currentIndex: index,
    answers: answers,
  );

  testWidgets('a short note disables Generate quiz (AC2)', (tester) async {
    await pumpTab(tester, state: const QuizState(), note: shortNote);

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Generate quiz'),
    );
    expect(button.onPressed, isNull);
    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsOneWidget,
    );
  });

  testWidgets('loading shows a progress indicator', (tester) async {
    await pumpTab(tester, state: const QuizState(status: QuizStatus.loading));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('failure shows the message with Retry (AC11)', (tester) async {
    await pumpTab(
      tester,
      state: const QuizState(
        status: QuizStatus.failure,
        errorMessage: 'AI is busy right now. Try again later.',
      ),
    );

    expect(find.text('AI is busy right now. Try again later.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => cubit.generate()).called(1);
  });

  testWidgets('shows one question with progress and 4 options (AC7)', (
    tester,
  ) async {
    await pumpTab(tester, state: playing(index: 1, answers: [0]));

    expect(find.text('2 / 5'), findsOneWidget);
    expect(find.text('Question 2?'), findsOneWidget);
    for (var o = 1; o <= 4; o++) {
      expect(find.text('Q2 option $o'), findsOneWidget);
    }
    expect(find.text('Next'), findsNothing);

    await tester.tap(find.text('Q2 option 3'));
    verify(() => cubit.answer(2)).called(1);
  });

  testWidgets('a right answer shows Correct and the explanation (AC7)', (
    tester,
  ) async {
    await pumpTab(tester, state: playing(answers: [0]));

    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('Because of reason 1.'), findsOneWidget);

    await tester.tap(find.text('Next'));
    verify(() => cubit.next()).called(1);
  });

  testWidgets('a wrong answer shows Not quite and the explanation (AC7)', (
    tester,
  ) async {
    await pumpTab(tester, state: playing(answers: [3]));

    expect(find.text('Not quite.'), findsOneWidget);
    expect(find.text('Because of reason 1.'), findsOneWidget);
  });

  testWidgets('the last question leads to the score', (tester) async {
    await pumpTab(tester, state: playing(index: 4, answers: [0, 0, 0, 0, 0]));

    expect(find.text('See score'), findsOneWidget);
  });

  testWidgets('the score screen shows x / 5 and both actions (AC8)', (
    tester,
  ) async {
    await pumpTab(
      tester,
      state: QuizState(
        status: QuizStatus.finished,
        questions: questions,
        currentIndex: 4,
        answers: const [0, 0, 2, 0, 0],
      ),
    );

    expect(find.text('3 / 5'), findsOneWidget);

    await tester.tap(find.text('Retry same quiz'));
    verify(() => cubit.retrySameQuiz()).called(1);

    await tester.tap(find.text('New quiz'));
    verify(() => cubit.newQuiz()).called(1);
  });
}
