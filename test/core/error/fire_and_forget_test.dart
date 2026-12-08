import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/error/fire_and_forget.dart';

void main() {
  test('returns at once without waiting for the write', () {
    final write = Completer<void>();

    fireAndForget(write.future);

    expect(write.isCompleted, isFalse);
  });

  test('swallows a later write error instead of leaking it', () async {
    final errors = <Object>[];
    await runZonedGuarded(() async {
      final write = Completer<void>();
      fireAndForget(write.future);
      write.completeError(StateError('rejected by the server'));
      await Future<void>.delayed(Duration.zero);
    }, (error, _) => errors.add(error));

    expect(errors, isEmpty);
  });
}
