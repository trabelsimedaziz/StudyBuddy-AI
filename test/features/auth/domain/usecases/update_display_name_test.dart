import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late UpdateDisplayName updateDisplayName;

  setUp(() {
    repository = MockAuthRepository();
    updateDisplayName = UpdateDisplayName(repository);
  });

  test('updates the display name with the trimmed value', () async {
    when(() => repository.updateDisplayName(any())).thenAnswer((_) async {});

    await updateDisplayName('  Aziz T  ');

    verify(() => repository.updateDisplayName('Aziz T')).called(1);
  });

  test('throws NetworkFailure when the repository fails', () async {
    when(() => repository.updateDisplayName(any()))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      updateDisplayName('Aziz'),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('throws ValidationFailure and skips the repository for a name that is too short', () async {
    await expectLater(
      updateDisplayName('A'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.updateDisplayName(any()));
  });
}
