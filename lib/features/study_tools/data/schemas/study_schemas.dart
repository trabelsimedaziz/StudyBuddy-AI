import 'package:firebase_ai/firebase_ai.dart';

import '../../../../core/ai/ai_config.dart';

/// Structured-output schemas sent with each request. The parser still
/// validates every response: the model may not honor them.
abstract final class StudySchemas {
  static final Schema summary = Schema.object(
    properties: {
      'bullets': Schema.array(items: Schema.string(), minItems: 3, maxItems: 6),
    },
  );

  static final Schema quiz = Schema.object(
    properties: {
      'questions': Schema.array(
        minItems: quizQuestionCount,
        maxItems: quizQuestionCount,
        items: Schema.object(
          properties: {
            'question': Schema.string(),
            'options': Schema.array(
              items: Schema.string(),
              minItems: 4,
              maxItems: 4,
            ),
            'correctIndex': Schema.integer(minimum: 0, maximum: 3),
            'explanation': Schema.string(),
          },
          propertyOrdering: [
            'question',
            'options',
            'correctIndex',
            'explanation',
          ],
        ),
      ),
    },
  );

  static final Schema flashcards = Schema.object(
    properties: {
      'cards': Schema.array(
        minItems: flashcardCount,
        maxItems: flashcardCount,
        items: Schema.object(
          properties: {'front': Schema.string(), 'back': Schema.string()},
          propertyOrdering: ['front', 'back'],
        ),
      ),
    },
  );
}
