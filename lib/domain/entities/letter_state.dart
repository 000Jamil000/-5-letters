import 'package:equatable/equatable.dart';

enum LetterState {
  empty,
  correct,
  present,
  absent,
}

class Letter extends Equatable {
  final String character;
  final LetterState state;
  final bool isAnimating;

  const Letter({
    required this.character,
    this.state = LetterState.empty,
    this.isAnimating = false,
  });

  Letter copyWith({
    String? character,
    LetterState? state,
    bool? isAnimating,
  }) {
    return Letter(
      character: character ?? this.character,
      state: state ?? this.state,
      isAnimating: isAnimating ?? this.isAnimating,
    );
  }

  @override
  List<Object?> get props => [character, state, isAnimating];
}
