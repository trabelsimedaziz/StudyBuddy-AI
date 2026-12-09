import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_flashcards.dart';
import 'flashcards_state.dart';

/// Flashcards tab (F3.3).
class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit({required this._generateFlashcards})
    : super(const FlashcardsState());

  final GenerateFlashcards _generateFlashcards;

  Note? _note;

  void open(Note note) => _note = note;

  /// Generates 8 cards (AC9).
  Future<void> generate() async {
    final note = _note;
    if (note == null || state.status == FlashcardsStatus.loading) return;
    emit(const FlashcardsState(status: FlashcardsStatus.loading));
    try {
      final cards = await _generateFlashcards(note);
      if (isClosed) return;
      emit(FlashcardsState(status: FlashcardsStatus.success, cards: cards));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  /// Shows card [index] (AC10).
  void goTo(int index) {
    if (state.status != FlashcardsStatus.success ||
        index < 0 ||
        index >= state.cards.length ||
        index == state.currentIndex) {
      return;
    }
    emit(
      FlashcardsState(
        status: FlashcardsStatus.success,
        cards: state.cards,
        currentIndex: index,
      ),
    );
  }
}
