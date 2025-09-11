import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/dictionary_model.dart';
import '../../core/constants/app_constants.dart';

class DictionaryRepository {
  static final DictionaryRepository _instance = DictionaryRepository._internal();
  factory DictionaryRepository() => _instance;
  DictionaryRepository._internal();

  final Map<String, DictionaryModel> _cache = {};

  /// Загружает словарь для указанной локали
  Future<DictionaryModel> loadDictionary(String locale) async {
    if (_cache.containsKey(locale)) {
      return _cache[locale]!;
    }

    try {
      final fileName = AppConstants.dictionaryFiles[locale];
      if (fileName == null) {
        throw Exception('Словарь для локали $locale не найден');
      }

      final jsonString = await rootBundle.loadString('assets/$fileName');
      final jsonData = json.decode(jsonString);
      final dictionary = DictionaryModel.fromJson(jsonData);
      
      _cache[locale] = dictionary;
      return dictionary;
    } catch (e) {
      throw Exception('Ошибка загрузки словаря для $locale: $e');
    }
  }

  /// Проверяет, существует ли слово в словаре
  Future<bool> isValidWord(String word, String locale) async {
    // Сначала проверяем базовые правила
    if (!_isValidRussianWord(word)) {
      return false;
    }
    
    try {
      final dictionary = await loadDictionary(locale);
      // Если слово есть в словаре - отлично
      if (dictionary.containsWord(word)) {
        return true;
      }
      
      // Если слова нет в словаре, но оно соответствует правилам - принимаем
      // Это позволяет играть с более широким набором слов
      return true;
    } catch (e) {
      // Если словарь не загружается, используем только базовую проверку
      return true; // Принимаем все валидные русские слова
    }
  }

  /// Базовая проверка русского слова (5 букв, только кириллица)
  bool _isValidRussianWord(String word) {
    if (word.length != 5) {
      return false;
    }
    
    final upperWord = word.toUpperCase();
    
    // Проверяем, что все символы - русские буквы
    final russianLetters = RegExp(r'^[А-ЯЁ]+$');
    if (!russianLetters.hasMatch(upperWord)) {
      return false;
    }
    
    // Исключаем слова с недопустимыми комбинациями
    final invalidPatterns = [
      RegExp(r'[ЪЬ]{2,}'), // Не может быть больше одной мягкой/твердой подписи подряд
      RegExp(r'^[ЪЬ]'), // Не может начинаться с мягкой/твердой подписи
      RegExp(r'[ЪЬ]$'), // Не может заканчиваться мягкой/твердой подписи
      RegExp(r'[Ё]{2,}'), // Не может быть больше одной Ё подряд
    ];
    
    for (final pattern in invalidPatterns) {
      if (pattern.hasMatch(upperWord)) {
        return false;
      }
    }
    
    // Проверяем, что слово содержит хотя бы одну гласную
    final vowels = RegExp(r'[АЕЁИОУЫЭЮЯ]');
    if (!vowels.hasMatch(upperWord)) {
      return false;
    }
    
    return true;
  }

  /// Возвращает случайное слово из словаря
  Future<String> getRandomWord(String locale) async {
    final dictionary = await loadDictionary(locale);
    return dictionary.getRandomWord();
  }

  /// Возвращает слово дня на основе даты и сида
  Future<String> getDailyWord(String locale, DateTime date, String seed) async {
    final solutions = await loadSolutionsDictionary(locale);
    return solutions.getDailyWord(date, seed);
  }

  /// Загружает словарь слов для загадывания
  Future<DictionaryModel> loadSolutionsDictionary(String locale) async {
    final cacheKey = '${locale}_solutions';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }

    try {
      final fileName = 'dictionaries/russian_5_letters_solutions.json';
      final jsonString = await rootBundle.loadString('assets/$fileName');
      final jsonData = json.decode(jsonString);
      final dictionary = DictionaryModel.fromJson(jsonData);
      
      _cache[cacheKey] = dictionary;
      return dictionary;
    } catch (e) {
      throw Exception('Ошибка загрузки словаря решений для $locale: $e');
    }
  }

  /// Получает размер словаря
  Future<int> getDictionarySize(String locale) async {
    final dictionary = await loadDictionary(locale);
    return dictionary.filteredWords.length;
  }

  /// Очищает кэш словарей
  void clearCache() {
    _cache.clear();
  }

  /// Проверяет, загружен ли словарь в кэш
  bool isDictionaryCached(String locale) {
    return _cache.containsKey(locale);
  }
}
