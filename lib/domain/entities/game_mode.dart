import 'package:equatable/equatable.dart';

enum GameModeType {
  daily,
  infinite,
  challenge,
}

class GameMode extends Equatable {
  final GameModeType type;
  final String name;
  final String description;
  final int maxGamesPerDay;
  final int baseReward;
  final bool isHardMode;
  final bool isAvailable;

  const GameMode({
    required this.type,
    required this.name,
    required this.description,
    this.maxGamesPerDay = 1,
    this.baseReward = 25,
    this.isHardMode = false,
    this.isAvailable = true,
  });

  GameMode copyWith({
    GameModeType? type,
    String? name,
    String? description,
    int? maxGamesPerDay,
    int? baseReward,
    bool? isHardMode,
    bool? isAvailable,
  }) {
    return GameMode(
      type: type ?? this.type,
      name: name ?? this.name,
      description: description ?? this.description,
      maxGamesPerDay: maxGamesPerDay ?? this.maxGamesPerDay,
      baseReward: baseReward ?? this.baseReward,
      isHardMode: isHardMode ?? this.isHardMode,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  List<Object?> get props => [
        type,
        name,
        description,
        maxGamesPerDay,
        baseReward,
        isHardMode,
        isAvailable,
      ];
}
