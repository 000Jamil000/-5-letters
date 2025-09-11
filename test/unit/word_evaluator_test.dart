import 'package:flutter_test/flutter_test.dart';
import 'package:word5_game/core/utils/word_evaluator.dart';
import 'package:word5_game/domain/entities/letter_state.dart';

void main() {
  group('WordEvaluator', () {
    group('evaluate', () {
      test('должен правильно оценивать точные совпадения', () {
        final result = WordEvaluator.evaluate('СЛОВО', 'СЛОВО');
        expect(result, [
          LetterState.correct,
          LetterState.correct,
          LetterState.correct,
          LetterState.correct,
          LetterState.correct,
        ]);
      });

      test('должен правильно оценивать частичные совпадения', () {
        final result = WordEvaluator.evaluate('СЛОВО', 'СОЛОВ');
        expect(result, [
          LetterState.correct,  // С
          LetterState.present,  // О (есть в слове, но в другой позиции)
          LetterState.present,  // Л (есть в слове, но в другой позиции)
          LetterState.present,  // О (есть в слове, но в другой позиции)
          LetterState.absent,   // В (нет в слове)
        ]);
      });

      test('должен правильно обрабатывать повторяющиеся буквы', () {
        final result = WordEvaluator.evaluate('ООООО', 'ООООО');
        expect(result, [
          LetterState.correct,
          LetterState.correct,
          LetterState.correct,
          LetterState.correct,
          LetterState.correct,
        ]);
      });

      test('должен правильно обрабатывать повторяющиеся буквы в догадке', () {
        final result = WordEvaluator.evaluate('СЛОВО', 'ООООО');
        expect(result, [
          LetterState.present,  // О (есть в слове)
          LetterState.absent,   // О (уже использована)
          LetterState.absent,   // О (уже использована)
          LetterState.absent,   // О (уже использована)
          LetterState.absent,   // О (уже использована)
        ]);
      });

      test('должен правильно обрабатывать отсутствующие буквы', () {
        final result = WordEvaluator.evaluate('СЛОВО', 'АБВГД');
        expect(result, [
          LetterState.absent,
          LetterState.absent,
          LetterState.absent,
          LetterState.absent,
          LetterState.absent,
        ]);
      });

      test('должен выбрасывать ошибку для слов неправильной длины', () {
        expect(
          () => WordEvaluator.evaluate('СЛОВО', 'СЛОВ'),
          throwsArgumentError,
        );
        expect(
          () => WordEvaluator.evaluate('СЛОВО', 'СЛОВОО'),
          throwsArgumentError,
        );
      });
    });

    group('isValidWord', () {
      test('должен возвращать true для валидного слова', () {
        final dictionary = ['СЛОВО', 'ДОМ', 'КОТ'];
        expect(WordEvaluator.isValidWord('СЛОВО', dictionary), true);
      });

      test('должен возвращать false для невалидного слова', () {
        final dictionary = ['СЛОВО', 'ДОМ', 'КОТ'];
        expect(WordEvaluator.isValidWord('НЕСУЩ', dictionary), false);
      });

      test('должен возвращать false для слова неправильной длины', () {
        final dictionary = ['СЛОВО', 'ДОМ', 'КОТ'];
        expect(WordEvaluator.isValidWord('ДОМ', dictionary), false);
      });
    });

    group('containsOnlyValidCharacters', () {
      test('должен возвращать true для русских букв', () {
        expect(WordEvaluator.containsOnlyValidCharacters('СЛОВО', 'ru'), true);
        expect(WordEvaluator.containsOnlyValidCharacters('АБВГД', 'ru'), true);
      });

      test('должен возвращать false для недопустимых символов', () {
        expect(WordEvaluator.containsOnlyValidCharacters('СЛОВО123', 'ru'), false);
        expect(WordEvaluator.containsOnlyValidCharacters('СЛОВО!', 'ru'), false);
      });

      test('должен возвращать true для английских букв', () {
        expect(WordEvaluator.containsOnlyValidCharacters('HELLO', 'en'), true);
        expect(WordEvaluator.containsOnlyValidCharacters('WORLD', 'en'), true);
      });
    });

    group('createEmojiGrid', () {
      test('должен создавать правильную эмодзи-сетку', () {
        final attempts = [
          [LetterState.correct, LetterState.present, LetterState.absent, LetterState.absent, LetterState.absent],
          [LetterState.correct, LetterState.correct, LetterState.correct, LetterState.correct, LetterState.correct],
        ];
        
        final result = WordEvaluator.createEmojiGrid(attempts);
        expect(result, '🟩🟨⬛⬛⬛\n🟩🟩🟩🟩🟩');
      });
    });

    group('calculateReward', () {
      test('должен правильно вычислять награду за 1 попытку', () {
        final reward = WordEvaluator.calculateReward(1, 25, 0);
        expect(reward, 50); // 25 * 2.0
      });

      test('должен правильно вычислять награду за 6 попыток', () {
        final reward = WordEvaluator.calculateReward(6, 25, 0);
        expect(reward, 20); // 25 * 0.8
      });

      test('должен применять множитель стрика', () {
        final reward = WordEvaluator.calculateReward(3, 25, 7);
        expect(reward, 56); // 25 * 1.5 * 1.5 (стрик 7 дней)
      });

      test('должен применять максимальный множитель стрика', () {
        final reward = WordEvaluator.calculateReward(3, 25, 30);
        expect(reward, 75); // 25 * 1.5 * 2.0 (стрик 30 дней)
      });
    });
  });
}
