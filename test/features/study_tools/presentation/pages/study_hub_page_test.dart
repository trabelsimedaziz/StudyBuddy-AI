import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/pages/study_hub_page.dart';

import '../../../../helpers/f3_mocks.dart';

void main() {
  late MockStudyHubCubit hub;
  late MockSummaryCubit summary;
  late MockQuizCubit quiz;
  late MockFlashcardsCubit flashcards;

  setUpAll(() => registerFallbackValue(longNote));

  setUp(() {
    hub = MockStudyHubCubit();
    summary = MockSummaryCubit();
    quiz = MockQuizCubit();
    flashcards = MockFlashcardsCubit();
    when(
      () => hub.open(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});
    when(() => hub.retry()).thenAnswer((_) async {});
    when(() => summary.state).thenReturn(const SummaryState());
    when(() => quiz.state).thenReturn(const QuizState());
    when(() => flashcards.state).thenReturn(const FlashcardsState());
    sl
      ..registerFactory<StudyHubCubit>(() => hub)
      ..registerFactory<SummaryCubit>(() => summary)
      ..registerFactory<QuizCubit>(() => quiz)
      ..registerFactory<FlashcardsCubit>(() => flashcards);
  });

  tearDown(() => sl.reset());

  Future<void> pumpPage(WidgetTester tester, StudyHubState state) async {
    whenListen(hub, const Stream<StudyHubState>.empty(), initialState: state);
    await tester.pumpWidget(
      const MaterialApp(
        home: StudyHubPage(subjectId: 's1', noteId: 'n1'),
      ),
    );
  }

  testWidgets('opens the note from the route ids and shows loading', (
    tester,
  ) async {
    await pumpPage(tester, const StudyHubState());

    verify(() => hub.open(subjectId: 's1', noteId: 'n1')).called(1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('a load failure shows the message and Retry', (tester) async {
    await pumpPage(
      tester,
      const StudyHubState(
        status: StudyHubStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    expect(find.text('No connection. Try again.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => hub.retry()).called(1);
  });

  testWidgets('a deleted note shows the message', (tester) async {
    await pumpPage(
      tester,
      const StudyHubState(
        status: StudyHubStatus.notFound,
        errorMessage: 'This note was deleted',
      ),
    );

    expect(find.text('This note was deleted'), findsOneWidget);
  });

  testWidgets('shows the title and the 3 tabs, and generates nothing on open '
      '(AC1)', (tester) async {
    await pumpPage(
      tester,
      StudyHubState(status: StudyHubStatus.loaded, note: longNote),
    );
    await tester.pumpAndSettle();

    expect(find.text('TCP'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Summary'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Quiz'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Flashcards'), findsOneWidget);
    expect(find.text('Generate summary'), findsOneWidget);
    verify(() => summary.open(longNote)).called(1);
    verifyNever(() => summary.generate());
  });

  testWidgets('each tab has its own Generate button (AC1)', (tester) async {
    await pumpPage(
      tester,
      StudyHubState(status: StudyHubStatus.loaded, note: longNote),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(Tab, 'Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Generate quiz'), findsOneWidget);

    await tester.tap(find.widgetWithText(Tab, 'Flashcards'));
    await tester.pumpAndSettle();
    expect(find.text('Generate flashcards'), findsOneWidget);

    verifyNever(() => quiz.generate());
    verifyNever(() => flashcards.generate());
  });
}
