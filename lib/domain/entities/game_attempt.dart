import 'package:equatable/equatable.dart';
import 'letter_state.dart';

class GameAttempt extends Equatable {
  final List<Letter> letters;
  final bool isSubmitted;
  final bool isEvaluated;
  final DateTime timestamp;

  const GameAttempt({
    required this.letters,
    this.isSubmitted = false,
    this.isEvaluated = false,
    required this.timestamp,
  });

  GameAttempt copyWith({
    List<Letter>? letters,
    bool? isSubmitted,
    bool? isEvaluated,
    DateTime? timestamp,
  }) {
    return GameAttempt(
      letters: letters ?? this.letters,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      isEvaluated: isEvaluated ?? this.isEvaluated,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  String get word => letters.map((l) => l.character).join();

  bool get isComplete => letters.length == 5 && letters.every((l) => l.character.isNotEmpty);

  @override
  List<Object?> get props => [letters, isSubmitted, isEvaluated, timestamp];
}
