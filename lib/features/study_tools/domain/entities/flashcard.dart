import 'package:equatable/equatable.dart';

/// One AI flashcard (F3.3). Not stored in v1.
class Flashcard extends Equatable {
  const Flashcard({required this.front, required this.back});

  /// A question or a term.
  final String front;

  /// The answer, at most 30 words (AC9).
  final String back;

  @override
  List<Object?> get props => [front, back];
}
