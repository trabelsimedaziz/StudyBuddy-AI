import 'package:firebase_ai/firebase_ai.dart';

import '../../../../core/error/failure.dart';

/// User-facing messages for AI errors (docs/specs/ai-study-tools.md).
abstract final class StudyAiMessages {
  /// Invalid output, network, App Check or any other error (AC11).
  static const String generic = "AI couldn't generate this. Try again.";

  /// Quota exceeded or model overloaded (spec § 7).
  static const String busy = 'AI is busy right now. Try again later.';
}

/// Maps anything thrown while calling the model to an [AiFailure].
AiFailure mapStudyAiError(Object error) => switch (error) {
  AiFailure() => error,
  QuotaExceeded() => const AiFailure(StudyAiMessages.busy),
  // The SDK reports 5xx as a plain FirebaseAIException('Server Error [503]: …').
  FirebaseAIException(:final message) when _isOverloaded(message) =>
    const AiFailure(StudyAiMessages.busy),
  // 400 / 404 / 401 / 403 arrive as ServerException: a config problem, not quota.
  _ => const AiFailure(StudyAiMessages.generic),
};

bool _isOverloaded(String message) =>
    message.startsWith('Server Error [503]') || message.contains('UNAVAILABLE');
