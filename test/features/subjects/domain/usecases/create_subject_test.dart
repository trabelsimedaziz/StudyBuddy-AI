import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject_palette.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;

  final color = SubjectPalette.colors.first;

  setUp(() => repository = MockSubjectsRepository());

  test('trims the name and creates the subject', () async {
    when(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenAnswer((_) async {});

    await CreateSubject(repository)(name: '  Networks ', colorValue: color);

    verify(() => repository.createSubject(name: 'Networks', colorValue: color))
        .called(1);
  });

  test('throws ValidationFailure for a blank name and calls nothing', () {
    expect(
      CreateSubject(repository)(name: '  ', colorValue: color),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });

  test('throws ValidationFailure for a color outside the palette', () {
    expect(
      CreateSubject(repository)(name: 'Networks', colorValue: 0xFF123456),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });

  test('lets a repository Failure through', () {
    when(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      CreateSubject(repository)(name: 'Networks', colorValue: color),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
