import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../constants/app_constants.dart';
import '../../data/repositories/dictionary_repository.dart';

class DailyWordService {
  static final DailyWordService _instance = DailyWordService._internal();
  factory DailyWordService() => _instance;
  DailyWordService._internal();

  final DictionaryRepository _dictionaryRepo = DictionaryRepository();

  /// Генерирует сид для слова дня на основе даты
  String generateSeed(DateTime date) {
    final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final combined = '$dateString-${AppConstants.secretKey}';
    final bytes = utf8.encode(combined);
    final digest = sha256.convert(bytes);
    return digest.toString().substring(0, 16);
  }

  /// Генерирует хеш решения для проверки
  String generateSolutionHash(String solution) {
    final bytes = utf8.encode('$solution-${AppConstants.secretKey}');
    final digest = sha256.convert(bytes);
    return 'sha256:${digest.toString()}';
  }

  /// Получает слово дня для указанной локали и даты
  Future<DailyWordData> getDailyWord(String locale, DateTime date) async {
    final seed = generateSeed(date);
    final word = await _dictionaryRepo.getDailyWord(locale, date, seed);
    final solutionHash = generateSolutionHash(word);
    
    return DailyWordData(
      word: word,
      seed: seed,
      solutionHash: solutionHash,
      date: date,
      locale: locale,
    );
  }

  /// Проверяет, что слово соответствует хешу
  bool verifySolution(String word, String solutionHash) {
    final expectedHash = generateSolutionHash(word);
    return expectedHash == solutionHash;
  }

  /// Создает подпись для результата игры
  String createGameSignature(String seed, String locale, List<String> attempts, bool victory, int elapsedMs) {
    final attemptsString = attempts.join(',');
    final data = '$seed-$locale-$attemptsString-$victory-$elapsedMs-${AppConstants.secretKey}';
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Проверяет подпись результата игры
  bool verifyGameSignature(String signature, String seed, String locale, List<String> attempts, bool victory, int elapsedMs) {
    final expectedSignature = createGameSignature(seed, locale, attempts, victory, elapsedMs);
    return signature == expectedSignature;
  }
}

class DailyWordData {
  final String word;
  final String seed;
  final String solutionHash;
  final DateTime date;
  final String locale;

  const DailyWordData({
    required this.word,
    required this.seed,
    required this.solutionHash,
    required this.date,
    required this.locale,
  });

  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'seed': seed,
      'solutionHash': solutionHash,
      'date': date.toIso8601String(),
      'locale': locale,
    };
  }

  factory DailyWordData.fromJson(Map<String, dynamic> json) {
    return DailyWordData(
      word: json['word'],
      seed: json['seed'],
      solutionHash: json['solutionHash'],
      date: DateTime.parse(json['date']),
      locale: json['locale'],
    );
  }
}
