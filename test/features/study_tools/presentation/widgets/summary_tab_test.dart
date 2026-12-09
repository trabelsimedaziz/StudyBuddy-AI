import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/summary_tab.dart';

import '../../../../helpers/f3_mocks.dart';

void main() {
  late MockSummaryCubit cubit;

  setUp(() {
    cubit = MockSummaryCubit();
    when(() => cubit.generate()).thenAnswer((_) async {});
  });

  Future<void> pumpTab(
    WidgetTester tester, {
    required SummaryState state,
    Note? note,
  }) async {
    whenListen(cubit, const Stream<SummaryState>.empty(), initialState: state);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<SummaryCubit>.value(
            value: cubit,
            child: SummaryTab(note: note ?? longNote),
          ),
        ),
      ),
    );
  }

  FilledButton generateButton(WidgetTester tester) =>
      tester.widget(find.widgetWithText(FilledButton, 'Generate summary'));

  testWidgets('a short note disables Generate and shows the hint (AC2)', (
    tester,
  ) async {
    await pumpTab(tester, state: const SummaryState(), note: shortNote);

    expect(generateButton(tester).onPressed, isNull);
    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsOneWidget,
    );
  });

  testWidgets('idle shows an enabled Generate button and calls the Cubit only '
      'when tapped (AC1)', (tester) async {
    await pumpTab(tester, state: const SummaryState());

    expect(generateButton(tester).onPressed, isNotNull);
    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsNothing,
    );
    verifyNever(() => cubit.generate());

    await tester.tap(find.text('Generate summary'));
    verify(() => cubit.generate()).called(1);
  });

  testWidgets('loading shows a progress indicator (AC3)', (tester) async {
    await pumpTab(
      tester,
      state: const SummaryState(status: SummaryStatus.loading),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Generate summary'), findsNothing);
  });

  testWidgets('failure shows the message and Retry generates again (AC11)', (
    tester,
  ) async {
    await pumpTab(
      tester,
      state: const SummaryState(
        status: SummaryStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    );

    expect(find.text("AI couldn't generate this. Try again."), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => cubit.generate()).called(1);
  });

  testWidgets('a summary shows its bullets, date and Regenerate (AC4)', (
    tester,
  ) async {
    await pumpTab(
      tester,
      state: SummaryState(
        status: SummaryStatus.success,
        summary: 'First point\nSecond point\nThird point',
        summaryUpdatedAt: DateTime(2026, 12, 2, 10),
      ),
    );

    expect(find.text('First point'), findsOneWidget);
    expect(find.text('Second point'), findsOneWidget);
    expect(find.text('Third point'), findsOneWidget);
    expect(find.text('Generated 2 Dec 2026'), findsOneWidget);
    expect(find.text('Your note changed since this summary'), findsNothing);

    await tester.tap(find.text('Regenerate'));
    verify(() => cubit.generate()).called(1);
  });

  testWidgets('shows the banner when the note changed since the summary '
      '(AC5)', (tester) async {
    await pumpTab(
      tester,
      state: const SummaryState(
        status: SummaryStatus.success,
        summary: 'A\nB\nC',
        noteChanged: true,
      ),
    );

    expect(find.text('Your note changed since this summary'), findsOneWidget);
    expect(find.text('Generated just now'), findsOneWidget);
  });
}
