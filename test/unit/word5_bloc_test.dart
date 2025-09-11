import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:word5_game/presentation/bloc/word5_bloc.dart';
import 'package:word5_game/domain/entities/game_mode.dart';

void main() {
  group('Word5Bloc', () {
    late Word5Bloc word5Bloc;

    setUp(() {
      word5Bloc = Word5Bloc();
    });

    tearDown(() {
      word5Bloc.close();
    });

    test('начальное состояние должно быть Word5Initial', () {
      expect(word5Bloc.state, const Word5Initial());
    });

    group('Word5GameStarted', () {
      blocTest<Word5Bloc, Word5State>(
        'должен перейти в состояние загрузки, а затем в игру',
        build: () => word5Bloc,
        act: (bloc) => bloc.add(
          const Word5GameStarted(
            mode: GameModeType.daily,
            locale: 'ru',
          ),
        ),
        expect: () => [
          const Word5Loading(),
          isA<Word5GameInProgress>(),
        ],
      );
    });

    group('Word5LetterAdded', () {
      blocTest<Word5Bloc, Word5State>(
        'должен добавить букву в текущую попытку',
        build: () => word5Bloc,
        seed: () => const Word5Loading(),
        act: (bloc) {
          bloc.add(
            const Word5GameStarted(
              mode: GameModeType.daily,
              locale: 'ru',
            ),
          );
          bloc.add(const Word5LetterAdded('С'));
        },
        expect: () => [
          const Word5Loading(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
        ],
        verify: (bloc) {
          final state = bloc.state as Word5GameInProgress;
          expect(state.currentAttempt.letters[0].character, 'С');
        },
      );

      blocTest<Word5Bloc, Word5State>(
        'не должен добавлять букву если слово уже полное',
        build: () => word5Bloc,
        seed: () => const Word5Loading(),
        act: (bloc) {
          bloc.add(
            const Word5GameStarted(
              mode: GameModeType.daily,
              locale: 'ru',
            ),
          );
          // Добавляем 5 букв
          for (int i = 0; i < 5; i++) {
            bloc.add(const Word5LetterAdded('С'));
          }
          // Пытаемся добавить 6-ю букву
          bloc.add(const Word5LetterAdded('С'));
        },
        expect: () => [
          const Word5Loading(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(), // 6-я буква не должна добавиться
        ],
        verify: (bloc) {
          final state = bloc.state as Word5GameInProgress;
          expect(state.currentAttempt.word.length, 5);
        },
      );
    });

    group('Word5LetterRemoved', () {
      blocTest<Word5Bloc, Word5State>(
        'должен удалить последнюю букву',
        build: () => word5Bloc,
        seed: () => const Word5Loading(),
        act: (bloc) {
          bloc.add(
            const Word5GameStarted(
              mode: GameModeType.daily,
              locale: 'ru',
            ),
          );
          bloc.add(const Word5LetterAdded('С'));
          bloc.add(const Word5LetterAdded('Л'));
          bloc.add(const Word5LetterRemoved());
        },
        expect: () => [
          const Word5Loading(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
        ],
        verify: (bloc) {
          final state = bloc.state as Word5GameInProgress;
          expect(state.currentAttempt.word, 'С');
        },
      );

      blocTest<Word5Bloc, Word5State>(
        'не должен удалять букву если слово пустое',
        build: () => word5Bloc,
        seed: () => const Word5Loading(),
        act: (bloc) {
          bloc.add(
            const Word5GameStarted(
              mode: GameModeType.daily,
              locale: 'ru',
            ),
          );
          bloc.add(const Word5LetterRemoved());
        },
        expect: () => [
          const Word5Loading(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
        ],
        verify: (bloc) {
          final state = bloc.state as Word5GameInProgress;
          expect(state.currentAttempt.word, '');
        },
      );
    });

    group('Word5WordSubmitted', () {
      blocTest<Word5Bloc, Word5State>(
        'должен показать ошибку если слово неполное',
        build: () => word5Bloc,
        seed: () => const Word5Loading(),
        act: (bloc) {
          bloc.add(
            const Word5GameStarted(
              mode: GameModeType.daily,
              locale: 'ru',
            ),
          );
          bloc.add(const Word5LetterAdded('С'));
          bloc.add(const Word5LetterAdded('Л'));
          bloc.add(const Word5WordSubmitted());
        },
        expect: () => [
          const Word5Loading(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
        ],
        verify: (bloc) {
          final state = bloc.state as Word5GameInProgress;
          expect(state.errorMessage, 'Слово должно содержать 5 букв');
        },
      );
    });

    group('Word5GameReset', () {
      blocTest<Word5Bloc, Word5State>(
        'должен сбросить игру в начальное состояние',
        build: () => word5Bloc,
        seed: () => const Word5Loading(),
        act: (bloc) {
          bloc.add(
            const Word5GameStarted(
              mode: GameModeType.daily,
              locale: 'ru',
            ),
          );
          bloc.add(const Word5GameReset());
        },
        expect: () => [
          const Word5Loading(),
          isA<Word5GameInProgress>(),
          const Word5Initial(),
        ],
      );
    });

    group('Word5HintUsed', () {
      blocTest<Word5Bloc, Word5State>(
        'должен показать сообщение о том, что подсказки не реализованы',
        build: () => word5Bloc,
        seed: () => const Word5Loading(),
        act: (bloc) {
          bloc.add(
            const Word5GameStarted(
              mode: GameModeType.daily,
              locale: 'ru',
            ),
          );
          bloc.add(const Word5HintUsed('reveal_letter'));
        },
        expect: () => [
          const Word5Loading(),
          isA<Word5GameInProgress>(),
          isA<Word5GameInProgress>(),
        ],
        verify: (bloc) {
          final state = bloc.state as Word5GameInProgress;
          expect(state.errorMessage, 'Подсказки пока не реализованы');
        },
      );
    });
  });
}
