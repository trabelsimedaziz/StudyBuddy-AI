import 'package:equatable/equatable.dart';

class Subject extends Equatable {
  const Subject({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  final String id;
  final String name;

  /// ARGB color from [SubjectPalette].
  final int colorValue;

  /// Null while a new subject's server timestamp is still pending.
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, name, colorValue, createdAt];
}
