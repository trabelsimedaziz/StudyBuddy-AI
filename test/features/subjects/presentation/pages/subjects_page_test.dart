import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_state.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject_palette.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy/features/subjects/presentation/pages/subjects_page.dart';

import '../../../auth/presentation/auth_test_helpers.dart';
import '../../../../helpers/f2_mocks.dart';
import '../../../../helpers/router_harness.dart';

void main() {
  late MockSubjectsCubit cubit;
  late MockAuthCubit authCubit;

  const networks = Subject(id: 's1', name: 'Networks', colorValue: 0xFF009688);
  const algebra = Subject(id: 's2', name: 'Algebra', colorValue: 0xFF3F51B5);
  const listed = SubjectsState(
    status: SubjectsStatus.success,
    subjects: [networks, algebra],
  );
  const empty = SubjectsState(status: SubjectsStatus.success);

  setUp(() {
    authCubit = MockAuthCubit();
    when(() => authCubit.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        user: AppUser(id: 'u1', email: 'a@b.co', displayName: 'Aziz'),
      ),
    );
    cubit = MockSubjectsCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(
      () => cubit.create(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => cubit.rename(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    ).thenAnswer((_) async => true);
    when(() => cubit.delete(any())).thenAnswer((_) async => true);
    sl.registerFactory<SubjectsCubit>(() => cubit);
  });

  tearDown(() => sl.reset());

  Future<GoRouter> pumpPage(
    WidgetTester tester,
    SubjectsState state, {
    bool settle = true,
  }) {
    when(() => cubit.state).thenReturn(state);
    return pumpRouter(
      tester,
      initialLocation: '/subjects',
      settle: settle,
      wrap: (app) =>
          BlocProvider<AuthCubit>.value(value: authCubit, child: app),
      routes: [
        GoRoute(
          path: '/subjects',
          builder: (_, _) => const SubjectsPage(),
          routes: [
            GoRoute(
              path: ':subjectId',
              builder: (_, state) => stubPage(
                'notes of ${state.pathParameters['subjectId']} '
                'named ${(state.extra as Subject?)?.name}',
              ),
            ),
          ],
        ),
        GoRoute(path: '/profile', builder: (_, _) => stubPage('profile')),
      ],
    );
  }

  Future<void> openMenu(
    WidgetTester tester,
    String subjectName,
    String item,
  ) async {
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, subjectName),
        matching: find.byTooltip('Subject actions'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(item).last);
    await tester.pumpAndSettle();
  }

  testWidgets('starts the live list', (tester) async {
    await pumpPage(tester, listed);

    verify(() => cubit.load()).called(1);
  });

  testWidgets('shows a progress indicator while loading', (tester) async {
    await pumpPage(
      tester,
      const SubjectsState(status: SubjectsStatus.loading),
      settle: false,
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('empty state renders the create button (AC1)', (tester) async {
    await pumpPage(tester, empty);

    expect(find.text('No subjects yet'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Create your first subject'),
      findsOneWidget,
    );
    expect(find.text('New subject'), findsNothing);
  });

  testWidgets('the empty-state button opens the new-subject sheet', (
    tester,
  ) async {
    await pumpPage(tester, empty);

    await tester.tap(find.text('Create your first subject'));
    await tester.pumpAndSettle();

    expect(find.text('New subject'), findsOneWidget);
    expect(find.byTooltip('Color 1'), findsOneWidget);
    expect(find.byTooltip('Color 8'), findsOneWidget);
  });

  testWidgets('shows the error with a Retry that reloads', (tester) async {
    await pumpPage(
      tester,
      const SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    expect(find.text('No connection. Try again.'), findsOneWidget);
    await tester.tap(find.text('Retry'));

    verify(() => cubit.load()).called(2);
  });

  testWidgets('lists each subject with its name and color (AC3)', (
    tester,
  ) async {
    await pumpPage(tester, listed);

    expect(find.text('Networks'), findsOneWidget);
    expect(find.text('Algebra'), findsOneWidget);
    final avatar = tester.widget<CircleAvatar>(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Networks'),
        matching: find.byType(CircleAvatar),
      ),
    );
    expect(avatar.backgroundColor, const Color(0xFF009688));
  });

  testWidgets('tapping a subject opens its notes with the subject', (
    tester,
  ) async {
    await pumpPage(tester, listed);

    await tester.tap(find.text('Networks'));
    await tester.pumpAndSettle();

    expect(find.text('notes of s1 named Networks'), findsOneWidget);
  });

  testWidgets('creates a subject with a name and a palette color (AC2)', (
    tester,
  ) async {
    await pumpPage(tester, listed);

    await tester.tap(find.text('New subject'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '  Databases ');
    await tester.tap(find.byTooltip('Color 3'));
    await tester.pump();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    verify(
      () => cubit.create(
        name: '  Databases ',
        colorValue: SubjectPalette.colors[2],
      ),
    ).called(1);
    expect(find.text('Create'), findsNothing);
  });

  testWidgets('the sheet rejects a blank name without creating', (
    tester,
  ) async {
    await pumpPage(tester, listed);

    await tester.tap(find.text('New subject'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create'));
    await tester.pump();

    expect(find.text('Name is required'), findsOneWidget);
    verifyNever(
      () => cubit.create(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    );
  });

  testWidgets('renames a subject from its tile menu (AC4)', (tester) async {
    await pumpPage(tester, listed);

    await openMenu(tester, 'Networks', 'Rename');
    expect(
      find.descendant(
        of: find.byType(TextFormField),
        matching: find.text('Networks'),
      ),
      findsOneWidget,
    );
    expect(find.byTooltip('Color 1'), findsNothing);
    await tester.enterText(find.byType(TextFormField), 'Networks II');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    verify(() => cubit.rename(subjectId: 's1', name: 'Networks II')).called(1);
  });

  testWidgets('delete asks with the note count, then deletes (AC5)', (
    tester,
  ) async {
    when(() => cubit.countNotes('s1')).thenAnswer((_) async => 3);
    await pumpPage(tester, listed);

    await openMenu(tester, 'Networks', 'Delete');

    expect(find.text('Delete Networks and its 3 notes?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    verify(() => cubit.delete('s1')).called(1);
  });

  testWidgets('cancelling the delete dialog deletes nothing', (tester) async {
    when(() => cubit.countNotes('s1')).thenAnswer((_) async => 1);
    await pumpPage(tester, listed);

    await openMenu(tester, 'Networks', 'Delete');
    expect(find.text('Delete Networks and its 1 note?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(() => cubit.delete(any()));
  });

  testWidgets('shows an action error in a snackbar', (tester) async {
    whenListen(
      cubit,
      Stream.value(listed.copyWith(actionError: 'No connection. Try again.')),
      initialState: listed,
    );

    await pumpPage(tester, listed);

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('No connection. Try again.'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the profile icon opens /profile', (tester) async {
    await pumpPage(tester, listed);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('profile'), findsOneWidget);
  });

  testWidgets('the profile button shows the user initial', (tester) async {
    await pumpPage(tester, listed);

    expect(
      find.descendant(of: find.byTooltip('Profile'), matching: find.text('A')),
      findsOneWidget,
    );
  });
}
