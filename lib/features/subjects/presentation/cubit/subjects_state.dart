import 'package:equatable/equatable.dart';

import '../../domain/entities/subject.dart';

enum SubjectsStatus { initial, loading, success, failure }

class SubjectsState extends Equatable {
  const SubjectsState({
    this.status = SubjectsStatus.initial,
    this.subjects = const [],
    this.errorMessage,
    this.actionError,
  });

  final SubjectsStatus status;
  final List<Subject> subjects;

  /// Why the list could not be loaded (shown with a Retry button).
  final String? errorMessage;

  /// Why a create, rename, delete or count failed (shown once in a
  /// snackbar); cleared by the next state.
  final String? actionError;

  SubjectsState copyWith({
    SubjectsStatus? status,
    List<Subject>? subjects,
    String? errorMessage,
    String? actionError,
  }) => SubjectsState(
    status: status ?? this.status,
    subjects: subjects ?? this.subjects,
    errorMessage: errorMessage,
    actionError: actionError,
  );

  @override
  List<Object?> get props => [status, subjects, errorMessage, actionError];
}
