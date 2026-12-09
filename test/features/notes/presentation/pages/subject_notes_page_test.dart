import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/notes/presentation/pages/subject_notes_page.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

import '../../../../helpers/f2_mocks.dart';
import '../../../../helpers/router_harness.dart';

void main() {
  late MockNotesCubit notesCubit;
  late MockSubjectsCubit subjectsCubit;

  final tcp = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'TCP',
    content: 'Line one\nLine two\nLine three',
    updatedAt: DateTime(2026, 12, 7),
  );
  NotesState listed({String? name = 'Networks'}) =>
      NotesState(status: NotesStatus.success, subjectName: name, notes: [tcp]);

  setUp(() {
    notesCubit = MockNotesCubit();
    subjectsCubit = MockSubjectsCubit();
    when(() => notesCubit.load(any(), subjectName: any(named: 'subjectName')))
        .thenAnswer((_) async {});
    when(() => notesCubit.retry()).thenAnswer((_) async {});
    when(() => subjectsCubit.state).thenReturn(const SubjectsState());
    sl
      ..registerFactory<NotesCubit>(() => notesCubit)
      ..registerFactory<SubjectsCubit>(() => subjectsCubit);
  });

  tearDown(() => sl.reset());

  Future<GoRouter> pumpPage(
    WidgetTester tester,
    NotesState state, {
    String? subjectName = 'Networks',
    int? subjectColor,
    bool settle = true,
  }) async {
    when(() => notesCubit.state).thenReturn(state);
    final router = await pumpRouter(
      tester,
      initialLocation: '/subjects',
      routes: [
        GoRoute(
          path: '/subjects',
          builder: (_, _) => stubPage('subjects list'),
          routes: [
            GoRoute(
              path: ':subjectId',
              builder: (_, state) => SubjectNotesPage(
                subjectId: state.pathParameters['subjectId']!,
                subjectName: subjectName,
                subjectColor: subjectColor,
              ),
              routes: [
                GoRoute(
                  path: 'notes/new',
                  builder: (_, _) => stubPage('new note editor'),
                ),
                GoRoute(
                  path: 'notes/:noteId',
                  builder: (_, state) =>
                      stubPage('editor for ${state.pathParameters['noteId']}'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    router.push('/subjects/s1');
    await settleOrPump(tester, settle: settle);
    return router;
  }

  Future<void> chooseMenu(WidgetTester tester, String item) async {
    await tester.tap(find.byTooltip('Subject actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(item));
    await tester.pumpAndSettle();
  }

  testWidgets('loads the subject notes with the name from navigation', (
    tester,
  ) async {
    await pumpPage(tester, listed());

    verify(() => notesCubit.load('s1', subjectName: 'Networks')).called(1);
    expect(find.widgetWithText(AppBar, 'Networks'), findsOneWidget);
  });

  testWidgets('falls back to "Notes" without a subject name', (tester) async {
    await pumpPage(tester, listed(name: null), subjectName: null);

    expect(find.widgetWithText(AppBar, 'Notes'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(CircleAvatar),
      ),
      findsNothing,
    );
  });

  testWidgets('shows the subject color dot in the app bar', (tester) async {
    await pumpPage(tester, listed(), subjectColor: 0xFF009688);

    final dot = tester.widget<CircleAvatar>(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(CircleAvatar),
      ),
    );
    expect(dot.backgroundColor, const Color(0xFF009688));
  });

  testWidgets('shows a Summary chip only on summarized notes', (tester) async {
    final summarized = Note(
      id: 'n2',
      subjectId: 's1',
      title: 'UDP',
      content: 'Fast',
      summary: '- Connectionless',
      updatedAt: DateTime(2026, 12, 6),
    );
    await pumpPage(
      tester,
      NotesState(
        status: NotesStatus.success,
        subjectName: 'Networks',
        notes: [tcp, summarized],
      ),
    );

    expect(find.widgetWithText(Chip, 'Summary'), findsOneWidget);
  });

  testWidgets('shows a progress indicator while loading', (tester) async {
    await pumpPage(
      tester,
      const NotesState(status: NotesStatus.loading),
      settle: false,
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('empty state offers a New note button that opens the editor '
      '(AC7)', (tester) async {
    await pumpPage(
      tester,
      const NotesState(status: NotesStatus.success, subjectName: 'Networks'),
    );

    expect(find.text('No notes yet'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'New note'));
    await tester.pumpAndSettle();

    expect(find.text('new note editor'), findsOneWidget);
  });

  testWidgets('shows the error with a Retry', (tester) async {
    await pumpPage(
      tester,
      const NotesState(
        status: NotesStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await tester.tap(find.text('Retry'));

    verify(() => notesCubit.retry()).called(1);
  });

  testWidgets('a tile shows title, 2 lines of content and the date (AC6)', (
    tester,
  ) async {
    await pumpPage(tester, listed());

    expect(find.text('TCP'), findsOneWidget);
    final content = tester.widget<Text>(find.text(tcp.content));
    expect(content.maxLines, 2);
    expect(find.text('Edited 7 Dec 2026'), findsOneWidget);
  });

  testWidgets('tapping a note opens it in the editor', (tester) async {
    await pumpPage(tester, listed());

    await tester.tap(find.text('TCP'));
    await tester.pumpAndSettle();

    expect(find.text('editor for n1'), findsOneWidget);
  });

  testWidgets('the floating action button opens the editor (AC8)', (
    tester,
  ) async {
    await pumpPage(tester, listed());

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('new note editor'), findsOneWidget);
  });

  testWidgets('Rename subject from the menu updates the title', (tester) async {
    when(() => subjectsCubit.rename(subjectId: 's1', name: 'Networks II'))
        .thenAnswer((_) async => true);
    await pumpPage(tester, listed());

    await chooseMenu(tester, 'Rename subject');
    await tester.enterText(find.byType(TextFormField), 'Networks II');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    verify(() => notesCubit.subjectRenamed('Networks II')).called(1);
  });

  testWidgets('Delete subject from the menu confirms, deletes and goes to '
      'the subjects list', (tester) async {
    when(() => subjectsCubit.countNotes('s1')).thenAnswer((_) async => 1);
    when(() => subjectsCubit.delete('s1')).thenAnswer((_) async => true);
    await pumpPage(tester, listed());

    await chooseMenu(tester, 'Delete subject');
    expect(find.text('Delete Networks and its 1 note?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    verify(() => subjectsCubit.delete('s1')).called(1);
    expect(find.text('subjects list'), findsOneWidget);
  });

  testWidgets('a failed subject action shows a snackbar', (tester) async {
    whenListen(
      subjectsCubit,
      Stream.value(
        const SubjectsState(actionError: 'No connection. Try again.'),
      ),
      initialState: const SubjectsState(),
    );

    await pumpPage(tester, listed());

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('No connection. Try again.'),
      ),
      findsOneWidget,
    );
  });
}
