import 'package:equatable/equatable.dart';
import 'game_attempt.dart';
import 'game_mode.dart';

enum GameStatus {
  notStarted,
  inProgress,
  won,
  lost,
  abandoned,
}

class GameSession extends Equatable {
  final String id;
  final GameMode mode;
  final String locale;
  final String dateUtc;
  final String seed;
  final String solutionHash;
  final String solution;
  final List<GameAttempt> attempts;
  final GameStatus status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int coinsAwarded;
  final int streakAfter;
  final String? serverSignature;
  final bool isHardMode;

  const GameSession({
    required this.id,
    required this.mode,
    required this.locale,
    required this.dateUtc,
    required this.seed,
    required this.solutionHash,
    required this.solution,
    this.attempts = const [],
    this.status = GameStatus.notStarted,
    required this.startedAt,
    this.endedAt,
    this.coinsAwarded = 0,
    this.streakAfter = 0,
    this.serverSignature,
    this.isHardMode = false,
  });

  GameSession copyWith({
    String? id,
    GameMode? mode,
    String? locale,
    String? dateUtc,
    String? seed,
    String? solutionHash,
    String? solution,
    List<GameAttempt>? attempts,
    GameStatus? status,
    DateTime? startedAt,
    DateTime? endedAt,
    int? coinsAwarded,
    int? streakAfter,
    String? serverSignature,
    bool? isHardMode,
  }) {
    return GameSession(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      locale: locale ?? this.locale,
      dateUtc: dateUtc ?? this.dateUtc,
      seed: seed ?? this.seed,
      solutionHash: solutionHash ?? this.solutionHash,
      solution: solution ?? this.solution,
      attempts: attempts ?? this.attempts,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      coinsAwarded: coinsAwarded ?? this.coinsAwarded,
      streakAfter: streakAfter ?? this.streakAfter,
      serverSignature: serverSignature ?? this.serverSignature,
      isHardMode: isHardMode ?? this.isHardMode,
    );
  }

  bool get isCompleted => status == GameStatus.won || status == GameStatus.lost;
  bool get isWon => status == GameStatus.won;
  bool get isLost => status == GameStatus.lost;
  int get attemptsCount => attempts.length;
  int get elapsedMs => endedAt?.difference(startedAt).inMilliseconds ?? 0;

  @override
  List<Object?> get props => [
        id,
        mode,
        locale,
        dateUtc,
        seed,
        solutionHash,
        solution,
        attempts,
        status,
        startedAt,
        endedAt,
        coinsAwarded,
        streakAfter,
        serverSignature,
        isHardMode,
      ];
}
