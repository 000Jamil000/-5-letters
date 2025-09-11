import 'package:json_annotation/json_annotation.dart';

part 'dictionary_model.g.dart';

@JsonSerializable()
class DictionaryModel {
  final String locale;
  final String version;
  final List<String> words;
  final List<String> blacklist;
  final List<String> whitelist;
  final DateTime lastUpdated;

  const DictionaryModel({
    required this.locale,
    required this.version,
    required this.words,
    this.blacklist = const [],
    this.whitelist = const [],
    required this.lastUpdated,
  });

  factory DictionaryModel.fromJson(Map<String, dynamic> json) =>
      _$DictionaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$DictionaryModelToJson(this);

  /// Возвращает отфильтрованный список слов
  List<String> get filteredWords {
    List<String> result = List.from(words);
    
    // Фильтруем только 5-буквенные слова
    result.removeWhere((word) => word.length != 5);
    
    // Убираем слова из черного списка
    result.removeWhere((word) => blacklist.contains(word.toUpperCase()));
    
    // Добавляем слова из белого списка (если есть)
    if (whitelist.isNotEmpty) {
      result.addAll(whitelist.where((word) => !result.contains(word) && word.length == 5));
    }
    
    return result;
  }

  /// Проверяет, содержит ли словарь слово
  bool containsWord(String word) {
    final normalizedWord = word.toUpperCase().replaceAll('Ё', 'Е');
    return filteredWords.contains(normalizedWord);
  }

  /// Возвращает случайное слово из словаря
  String getRandomWord() {
    if (filteredWords.isEmpty) {
      throw StateError('Словарь пуст');
    }
    return filteredWords[(DateTime.now().millisecondsSinceEpoch % filteredWords.length)];
  }

  /// Возвращает слово дня на основе даты и сида
  String getDailyWord(DateTime date, String seed) {
    if (filteredWords.isEmpty) {
      throw StateError('Словарь пуст');
    }
    
    // Создаем детерминированный индекс на основе даты и сида
    final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final combined = '$dateString-$seed-$locale';
    final hash = combined.hashCode.abs();
    final index = hash % filteredWords.length;
    
    return filteredWords[index];
  }
}
