import 'package:equatable/equatable.dart';

class GameStats extends Equatable {
  final int currentStreak;
  final int bestStreak;
  final int totalPlayed;
  final int totalWon;
  final double winRate;
  final Map<int, int> distribution; // attempts -> count
  final DateTime lastPlayed;
  final int totalCoinsEarned;
  final int gamesToday;
  final int maxGamesToday;

  const GameStats({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.totalPlayed = 0,
    this.totalWon = 0,
    this.winRate = 0.0,
    this.distribution = const {},
    required this.lastPlayed,
    this.totalCoinsEarned = 0,
    this.gamesToday = 0,
    this.maxGamesToday = 1,
  });

  GameStats copyWith({
    int? currentStreak,
    int? bestStreak,
    int? totalPlayed,
    int? totalWon,
    double? winRate,
    Map<int, int>? distribution,
    DateTime? lastPlayed,
    int? totalCoinsEarned,
    int? gamesToday,
    int? maxGamesToday,
  }) {
    return GameStats(
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      totalPlayed: totalPlayed ?? this.totalPlayed,
      totalWon: totalWon ?? this.totalWon,
      winRate: winRate ?? this.winRate,
      distribution: distribution ?? this.distribution,
      lastPlayed: lastPlayed ?? this.lastPlayed,
      totalCoinsEarned: totalCoinsEarned ?? this.totalCoinsEarned,
      gamesToday: gamesToday ?? this.gamesToday,
      maxGamesToday: maxGamesToday ?? this.maxGamesToday,
    );
  }

  bool get canPlayToday => gamesToday < maxGamesToday;
  bool get hasPlayedToday => gamesToday > 0;

  @override
  List<Object?> get props => [
        currentStreak,
        bestStreak,
        totalPlayed,
        totalWon,
        winRate,
        distribution,
        lastPlayed,
        totalCoinsEarned,
        gamesToday,
        maxGamesToday,
      ];
}
