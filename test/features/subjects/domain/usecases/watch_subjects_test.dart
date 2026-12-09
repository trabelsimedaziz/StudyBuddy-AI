import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject_palette.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;

  final color = SubjectPalette.colors.first;

  final networks = Subject(
    id: 's1',
    name: 'Networks',
    colorValue: color,
    createdAt: DateTime(2026, 12, 1),
  );

  setUp(() => repository = MockSubjectsRepository());

  test('returns the repository stream', () {
    when(() => repository.watchSubjects())
        .thenAnswer((_) => Stream.value([networks]));

    expect(WatchSubjects(repository)(), emits([networks]));
  });

  test('forwards a stream error as a Failure', () {
    when(() => repository.watchSubjects()).thenAnswer(
      (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
    );

    expect(WatchSubjects(repository)(), emitsError(isA<NetworkFailure>()));
  });
}
