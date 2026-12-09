import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;

  setUp(() => repository = MockSubjectsRepository());

  test('deletes the subject', () async {
    when(() => repository.deleteSubject(any())).thenAnswer((_) async {});

    await DeleteSubject(repository)('s1');

    verify(() => repository.deleteSubject('s1')).called(1);
  });

  test('lets a repository Failure through', () {
    when(() => repository.deleteSubject(any()))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(DeleteSubject(repository)('s1'), throwsA(isA<NetworkFailure>()));
  });
}
