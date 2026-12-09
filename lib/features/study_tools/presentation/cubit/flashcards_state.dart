import 'package:equatable/equatable.dart';

import '../../domain/entities/flashcard.dart';

enum FlashcardsStatus { initial, loading, success, failure }

class FlashcardsState extends Equatable {
  const FlashcardsState({
    this.status = FlashcardsStatus.initial,
    this.cards = const [],
    this.currentIndex = 0,
    this.errorMessage,
  });

  final FlashcardsStatus status;
  final List<Flashcard> cards;

  /// Index of the card on screen, for the `3 / 8` counter (AC10).
  final int currentIndex;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, cards, currentIndex, errorMessage];
}
