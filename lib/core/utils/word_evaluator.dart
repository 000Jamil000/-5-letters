import '../constants/app_constants.dart';
import '../../domain/entities/letter_state.dart';

class WordEvaluator {
  /// Оценивает догадку игрока против загаданного слова
  /// Возвращает список состояний букв (correct, present, absent)
  static List<LetterState> evaluate(String solution, String guess) {
    print('WordEvaluator.evaluate: solution="$solution" (${solution.length}), guess="$guess" (${guess.length})');
    if (solution.length != AppConstants.wordLength || 
        guess.length != AppConstants.wordLength) {
      throw ArgumentError('Слова должны быть длиной ${AppConstants.wordLength} букв. Получено: solution=${solution.length}, guess=${guess.length}');
    }

    final solutionUpper = solution.toUpperCase();
    final guessUpper = guess.toUpperCase();
    
    final result = List<LetterState>.filled(AppConstants.wordLength, LetterState.absent);
    final solutionChars = List<String>.from(solutionUpper.split(''));
    final guessChars = List<String>.from(guessUpper.split(''));

    // Сначала отмечаем точные совпадения (зеленые)
    for (int i = 0; i < AppConstants.wordLength; i++) {
      if (guessChars[i] == solutionChars[i]) {
        final letter = guessChars[i];
        result[i] = LetterState.correct;
        solutionChars[i] = ''; // Убираем использованную букву
        guessChars[i] = ''; // Помечаем как обработанную
        print('Точное совпадение: позиция $i, буква $letter');
      }
    }

    // Затем отмечаем буквы, которые есть в слове, но в другой позиции (желтые)
    for (int i = 0; i < AppConstants.wordLength; i++) {
      if (guessChars[i] != '') { // Если буква еще не обработана
        final charIndex = solutionChars.indexOf(guessChars[i]);
        if (charIndex != -1) {
          result[i] = LetterState.present;
          solutionChars[charIndex] = ''; // Убираем использованную букву
        }
      }
    }

    print('Финальный результат оценки: $result');
    return result;
  }

  /// Проверяет, является ли слово валидным (существует в словаре)
  static bool isValidWord(String word, List<String> dictionary) {
    if (word.length != AppConstants.wordLength) return false;
    
    final normalizedWord = _normalizeWord(word);
    return dictionary.contains(normalizedWord);
  }

  /// Нормализует слово для сравнения (убирает ё, приводит к верхнему регистру)
  static String _normalizeWord(String word) {
    return word
        .toUpperCase()
        .replaceAll('Ё', 'Е')
        .replaceAll('ё', 'Е');
  }

  /// Проверяет, содержит ли слово только допустимые символы
  static bool containsOnlyValidCharacters(String word, String locale) {
    final validChars = _getValidCharacters(locale);
    return word.split('').every((char) => validChars.contains(char.toUpperCase()));
  }

  /// Возвращает список допустимых символов для локали
  static List<String> _getValidCharacters(String locale) {
    switch (locale.toLowerCase()) {
      case 'ru':
        return 'АБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ'.split('');
      case 'uk':
        return 'АБВГҐДЕЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯ'.split('');
      case 'en':
        return 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
      default:
        return 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
    }
  }

  /// Создает эмодзи-представление результата игры для шаринга
  static String createEmojiGrid(List<List<LetterState>> attempts) {
    final emojiMap = {
      LetterState.correct: '🟩',
      LetterState.present: '🟨',
      LetterState.absent: '⬛',
    };

    final buffer = StringBuffer();
    for (final attempt in attempts) {
      for (final state in attempt) {
        buffer.write(emojiMap[state] ?? '⬛');
      }
      buffer.writeln();
    }
    return buffer.toString().trim();
  }

  /// Вычисляет награду в коинах на основе количества попыток
  static int calculateReward(int attempts, int baseReward, int streak) {
    double multiplier = 1.0;
    
    // Множитель за количество попыток (меньше попыток = больше награда)
    switch (attempts) {
      case 1:
        multiplier = 2.0;
        break;
      case 2:
        multiplier = 1.8;
        break;
      case 3:
        multiplier = 1.5;
        break;
      case 4:
        multiplier = 1.2;
        break;
      case 5:
        multiplier = 1.0;
        break;
      case 6:
        multiplier = 0.8;
        break;
      default:
        multiplier = 0.5;
    }

    // Множитель за стрик
    if (streak >= 30) {
      multiplier *= AppConstants.streak30Multiplier;
    } else if (streak >= 7) {
      multiplier *= AppConstants.streak7Multiplier;
    } else if (streak >= 2) {
      multiplier *= AppConstants.streak2Multiplier;
    }

    return (baseReward * multiplier).round();
  }
}
