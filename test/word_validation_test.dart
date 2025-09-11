import 'package:flutter_test/flutter_test.dart';
import 'package:word5_game/data/repositories/dictionary_repository.dart';

void main() {
  group('Word Validation Tests', () {
    late DictionaryRepository repository;

    setUp(() {
      repository = DictionaryRepository();
    });

    test('должен принимать валидные русские слова', () async {
      final validWords = [
        'СТОЛБ',
        'ДОМОК',
        'КОТИК',
        'МАМКА',
        'ПАПКА',
        'СЛОВО',
        'ИГРАТ',
        'ВОДКА',
        'ЗЕМЛЯ',
        'НЕБОС',
      ];

      for (final word in validWords) {
        final result = await repository.isValidWord(word, 'ru');
        expect(result, true, reason: 'Слово "$word" должно быть валидным');
      }
    });

    test('должен отклонять невалидные слова', () async {
      final invalidWords = [
        '12345', // цифры
        'HELLO', // английские буквы
        'СТ', // слишком короткое
        'СТОЛБИК', // слишком длинное
        'ЪЪЪЪЪ', // только твердые знаки
        'ЬЬЬЬЬ', // только мягкие знаки
        'ЪСТОЛ', // начинается с твердого знака
        'СТОЛЪ', // заканчивается твердым знаком
        'СТОЛЬ', // заканчивается мягким знаком
        'ЪЪЪЪЪ', // только твердые знаки
        'ЬЬЬЬЬ', // только мягкие знаки
      ];

      for (final word in invalidWords) {
        final result = await repository.isValidWord(word, 'ru');
        expect(result, false, reason: 'Слово "$word" должно быть невалидным');
      }
    });

    test('должен принимать слова с Ё', () async {
      final wordsWithYo = [
        'ЁЖИКИ',
        'ЁЛОЧК',
        'ЁМКОС',
        'ЁРШИК',
        'ЁРШИК',
      ];

      for (final word in wordsWithYo) {
        final result = await repository.isValidWord(word, 'ru');
        expect(result, true, reason: 'Слово "$word" с Ё должно быть валидным');
      }
    });

    test('должен отклонять слова без гласных', () async {
      final wordsWithoutVowels = [
        'БРВГД', // нет гласных
        'КРВГД', // нет гласных
        'ПРВГД', // нет гласных
      ];

      for (final word in wordsWithoutVowels) {
        final result = await repository.isValidWord(word, 'ru');
        expect(result, false, reason: 'Слово "$word" без гласных должно быть невалидным');
      }
    });
  });
}
