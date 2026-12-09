import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_form_status.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';

class MockUpdateDisplayName extends Mock implements UpdateDisplayName {}

void main() {
  late MockUpdateDisplayName updateDisplayName;

  setUp(() => updateDisplayName = MockUpdateDisplayName());

  blocTest<ProfileCubit, ProfileState>(
    'emits [loading, success] with the trimmed saved name',
    build: () => ProfileCubit(updateDisplayName: updateDisplayName),
    setUp: () => when(() => updateDisplayName(any())).thenAnswer((_) async {}),
    act: (cubit) => cubit.save('  Bea '),
    expect: () => const [
      ProfileState(status: AuthFormStatus.loading),
      ProfileState(status: AuthFormStatus.success, savedDisplayName: 'Bea'),
    ],
    verify: (_) => verify(() => updateDisplayName('  Bea ')).called(1),
  );

  blocTest<ProfileCubit, ProfileState>(
    'emits [loading, failure] when the save fails',
    build: () => ProfileCubit(updateDisplayName: updateDisplayName),
    setUp: () =>
        when(() => updateDisplayName(any()))
            .thenThrow(const NetworkFailure('No connection. Try again.')),
    act: (cubit) => cubit.save('Bea'),
    expect: () => const [
      ProfileState(status: AuthFormStatus.loading),
      ProfileState(
        status: AuthFormStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
