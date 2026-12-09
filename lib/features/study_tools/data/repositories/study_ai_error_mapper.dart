import 'package:firebase_ai/firebase_ai.dart';

import '../../../../core/error/failure.dart';

/// User-facing messages for AI errors (docs/specs/ai-study-tools.md).
abstract final class StudyAiMessages {
  /// Invalid output, network, App Check or any other error (AC11).
  static const String generic = "AI couldn't generate this. Try again.";

  /// Quota exceeded or model unavailable (spec § 7).
  static const String busy = 'AI is busy right now. Try again later.';
}

/// Maps anything thrown while calling the model to an [AiFailure].
AiFailure mapStudyAiError(Object error) => switch (error) {
  AiFailure() => error,
  QuotaExceeded() || ServerException() => const AiFailure(StudyAiMessages.busy),
  _ => const AiFailure(StudyAiMessages.generic),
};
