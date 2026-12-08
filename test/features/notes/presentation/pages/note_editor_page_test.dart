import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:studybuddy/features/notes/presentation/pages/note_editor_page.dart';

import '../../../../helpers/f2_mocks.dart';
import '../../../../helpers/router_harness.dart';

void main() {
  late MockNoteEditorCubit cubit;

  const tcp = Note(id: 'n1', subjectId: 's1', title: 'TCP', content: 'Body');
  const loading = NoteEditorState(status: NoteEditorStatus.loading);

  setUp(() {
    cubit = MockNoteEditorCubit();
    when(
      () => cubit.open(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => cubit.save(
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenAnswer((_) async {});
    when(() => cubit.delete()).thenAnswer((_) async {});
    when(() => cubit.retry()).thenAnswer((_) async {});
    sl.registerFactory<NoteEditorCubit>(() => cubit);
  });

  tearDown(() => sl.reset());

  /// Opens the editor on top of a stub notes list, so pop has somewhere to
  /// go. [states] are emitted after [initial], like the real Cubit.
  Future<GoRouter> pumpEditor(
    WidgetTester tester, {
    String? noteId,
    NoteEditorState initial = loading,
    List<NoteEditorState> states = const [],
    bool settle = true,
  }) async {
    whenListen(cubit, Stream.fromIterable(states), initialState: initial);
    final router = await pumpRouter(
      tester,
      initialLocation: '/subjects/s1',
      routes: [
        GoRoute(
          path: '/subjects/:subjectId',
          builder: (_, _) => stubPage('notes list'),
          routes: [
            GoRoute(
              path: 'notes/new',
              builder: (_, _) => const NoteEditorPage(subjectId: 's1'),
            ),
            GoRoute(
              path: 'notes/:noteId',
              builder: (_, state) => NoteEditorPage(
                subjectId: 's1',
                noteId: state.pathParameters['noteId'],
              ),
              routes: [
                GoRoute(path: 'study', builder: (_, _) => stubPage('study')),
              ],
            ),
          ],
        ),
      ],
    );
    router.push(
      noteId == null ? '/subjects/s1/notes/new' : '/subjects/s1/notes/$noteId',
    );
    await settleOrPump(tester, settle: settle);
    return router;
  }

  Future<void> pumpNewNote(WidgetTester tester) =>
      pumpEditor(tester, states: const [NoteEditorState()]);

  Future<void> pumpExistingNote(WidgetTester tester) => pumpEditor(
    tester,
    noteId: 'n1',
    states: const [NoteEditorState(note: tcp)],
  );

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  group('new note', () {
    testWidgets('opens empty, titled "New note", without Study or Delete', (
      tester,
    ) async {
      await pumpNewNote(tester);

      verify(() => cubit.open(subjectId: 's1')).called(1);
      expect(find.text('New note'), findsOneWidget);
      expect(find.byTooltip('Study'), findsNothing);
      expect(find.byTooltip('Delete note'), findsNothing);
      expect(find.text('Study with AI'), findsNothing);
    });

    testWidgets('requires a title and does not save without one (AC9)', (
      tester,
    ) async {
      await pumpNewNote(tester);

      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(find.text('Title is required'), findsOneWidget);
      verifyNever(
        () => cubit.save(
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      );
    });

    testWidgets('shows a live content counter up to 20 000 (AC9)', (
      tester,
    ) async {
      await pumpNewNote(tester);
      expect(find.text('0/20000'), findsOneWidget);

      await tester.enterText(field('Content'), 'Hello');
      await tester.pump();

      expect(find.text('5/20000'), findsOneWidget);
    });

    testWidgets('saves the entered title and content (AC10)', (tester) async {
      await pumpNewNote(tester);

      await tester.enterText(field('Title'), 'TCP');
      await tester.enterText(field('Content'), 'Handshake');
      await tester.tap(find.text('Save'));
      await tester.pump();

      verify(() => cubit.save(title: 'TCP', content: 'Handshake')).called(1);
    });

    testWidgets('returns to the list once saved (AC10)', (tester) async {
      await pumpEditor(
        tester,
        states: const [
          NoteEditorState(),
          NoteEditorState(status: NoteEditorStatus.saving),
          NoteEditorState(status: NoteEditorStatus.saved),
        ],
      );

      expect(find.text('notes list'), findsOneWidget);
      expect(find.byType(NoteEditorPage), findsNothing);
    });

    testWidgets('leaves at once when nothing was typed', (tester) async {
      await pumpNewNote(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsNothing);
      expect(find.text('notes list'), findsOneWidget);
    });

    testWidgets('asks "Discard changes?" when leaving with unsaved text '
        '(AC11)', (tester) async {
      await pumpNewNote(tester);
      await tester.enterText(field('Title'), 'Draft');

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);

      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.byType(NoteEditorPage), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('notes list'), findsOneWidget);
    });

    testWidgets('shows a spinner on Save while saving', (tester) async {
      await pumpEditor(
        tester,
        states: const [
          NoteEditorState(),
          NoteEditorState(status: NoteEditorStatus.saving),
        ],
        settle: false,
      );

      final save = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(save.onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows a save error in a snackbar and stays', (tester) async {
      await pumpEditor(
        tester,
        states: const [
          NoteEditorState(),
          NoteEditorState(status: NoteEditorStatus.saving),
          NoteEditorState(
            status: NoteEditorStatus.actionFailure,
            errorMessage: 'No connection. Try again.',
          ),
        ],
      );

      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text('No connection. Try again.'),
        ),
        findsOneWidget,
      );
      expect(find.byType(NoteEditorPage), findsOneWidget);
    });
  });

  group('existing note', () {
    testWidgets('opens the note with its title and content filled in', (
      tester,
    ) async {
      await pumpExistingNote(tester);

      verify(() => cubit.open(subjectId: 's1', noteId: 'n1')).called(1);
      expect(find.text('Edit note'), findsOneWidget);
      expect(
        find.descendant(of: field('Title'), matching: find.text('TCP')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: field('Content'), matching: find.text('Body')),
        findsOneWidget,
      );
    });

    testWidgets('leaves without asking when unchanged', (tester) async {
      await pumpExistingNote(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('notes list'), findsOneWidget);
    });

    testWidgets('Study opens the study route (AC12)', (tester) async {
      await pumpExistingNote(tester);

      await tester.tap(find.byTooltip('Study'));
      await tester.pumpAndSettle();

      expect(find.text('study'), findsOneWidget);
    });

    testWidgets('"Study with AI" also opens the study route (AC12)', (
      tester,
    ) async {
      await pumpExistingNote(tester);

      await tester.tap(find.text('Study with AI'));
      await tester.pumpAndSettle();

      expect(find.text('study'), findsOneWidget);
    });

    testWidgets('Delete asks for confirmation, then deletes (AC13)', (
      tester,
    ) async {
      await pumpExistingNote(tester);

      await tester.tap(find.byTooltip('Delete note'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this note?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      verify(() => cubit.delete()).called(1);
    });

    testWidgets('cancelling the delete keeps the note', (tester) async {
      await pumpExistingNote(tester);

      await tester.tap(find.byTooltip('Delete note'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNever(() => cubit.delete());
    });

    testWidgets('returns to the list once deleted (AC13)', (tester) async {
      await pumpEditor(
        tester,
        noteId: 'n1',
        states: const [
          NoteEditorState(note: tcp),
          NoteEditorState(status: NoteEditorStatus.deleting, note: tcp),
          NoteEditorState(status: NoteEditorStatus.deleted, note: tcp),
        ],
      );

      expect(find.text('notes list'), findsOneWidget);
    });

    testWidgets('a deleted note shows "This note was deleted" and goes back '
        '(spec § 7)', (tester) async {
      await pumpEditor(
        tester,
        noteId: 'gone',
        states: const [
          NoteEditorState(
            status: NoteEditorStatus.notFound,
            errorMessage: 'This note was deleted',
          ),
        ],
      );

      expect(find.text('notes list'), findsOneWidget);
      expect(find.text('This note was deleted'), findsOneWidget);
    });

    testWidgets('shows a spinner while the note loads', (tester) async {
      await pumpEditor(tester, noteId: 'n1', settle: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(field('Title'), findsNothing);
    });

    testWidgets('shows a load error with a Retry', (tester) async {
      await pumpEditor(
        tester,
        noteId: 'n1',
        states: const [
          NoteEditorState(
            status: NoteEditorStatus.loadFailure,
            errorMessage: 'No connection. Try again.',
          ),
        ],
      );

      expect(find.text('No connection. Try again.'), findsOneWidget);
      await tester.tap(find.text('Retry'));

      verify(() => cubit.retry()).called(1);
    });
  });
}
