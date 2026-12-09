import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/flashcards_tab.dart';

import '../../../../helpers/f3_mocks.dart';

void main() {
  late MockFlashcardsCubit cubit;

  setUp(() {
    cubit = MockFlashcardsCubit();
    when(() => cubit.generate()).thenAnswer((_) async {});
  });

  Future<void> pumpTab(
    WidgetTester tester, {
    required FlashcardsState state,
  }) async {
    whenListen(
      cubit,
      const Stream<FlashcardsState>.empty(),
      initialState: state,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<FlashcardsCubit>.value(
            value: cubit,
            child: FlashcardsTab(note: longNote),
          ),
        ),
      ),
    );
  }

  FlashcardsState showing([int index = 0]) => FlashcardsState(
    status: FlashcardsStatus.success,
    cards: eightCards(),
    currentIndex: index,
  );

  testWidgets('idle shows Generate flashcards and calls the Cubit on tap', (
    tester,
  ) async {
    await pumpTab(tester, state: const FlashcardsState());

    await tester.tap(find.text('Generate flashcards'));
    verify(() => cubit.generate()).called(1);
  });

  testWidgets('loading shows a progress indicator', (tester) async {
    await pumpTab(
      tester,
      state: const FlashcardsState(status: FlashcardsStatus.loading),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('failure shows the message with Retry (AC11)', (tester) async {
    await pumpTab(
      tester,
      state: const FlashcardsState(
        status: FlashcardsStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    );

    await tester.tap(find.text('Retry'));
    verify(() => cubit.generate()).called(1);
  });

  testWidgets('shows the counter and the front of the card (AC10)', (
    tester,
  ) async {
    await pumpTab(tester, state: showing(2));
    await tester.pumpAndSettle();

    expect(find.text('3 / 8'), findsOneWidget);
    expect(find.text('Front 3'), findsOneWidget);
    expect(find.text('Back 3'), findsNothing);
  });

  testWidgets('tapping the card flips it to the answer (AC10)', (tester) async {
    await pumpTab(tester, state: showing());

    await tester.tap(find.text('Front 1'));
    await tester.pumpAndSettle();

    expect(find.text('Back 1'), findsOneWidget);
    expect(find.text('Front 1'), findsNothing);

    await tester.tap(find.text('Back 1'));
    await tester.pumpAndSettle();

    expect(find.text('Front 1'), findsOneWidget);
  });

  testWidgets('swiping moves to the next card (AC10)', (tester) async {
    await pumpTab(tester, state: showing());

    await tester.fling(find.text('Front 1'), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();

    verify(() => cubit.goTo(1)).called(1);
  });

  testWidgets('Next moves forward, Previous is disabled on the first card', (
    tester,
  ) async {
    await pumpTab(tester, state: showing());

    final previous = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_left),
    );
    expect(previous.onPressed, isNull);

    await tester.tap(find.byTooltip('Next card'));
    await tester.pumpAndSettle();

    verify(() => cubit.goTo(1)).called(1);
  });
}
