import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/entities/game_attempt.dart';
import '../../domain/entities/letter_state.dart';
import '../../domain/entities/game_mode.dart';
import '../../core/utils/word_evaluator.dart';
import '../../core/utils/daily_word_service.dart';
import '../../data/repositories/dictionary_repository.dart';

// Events
abstract class Word5Event extends Equatable {
  const Word5Event();

  @override
  List<Object?> get props => [];
}

class Word5GameStarted extends Word5Event {
  final GameMode mode;
  final String locale;

  const Word5GameStarted({
    required this.mode,
    required this.locale,
  });

  @override
  List<Object?> get props => [mode, locale];
}

class Word5LetterAdded extends Word5Event {
  final String letter;

  const Word5LetterAdded(this.letter);

  @override
  List<Object?> get props => [letter];
}

class Word5LetterRemoved extends Word5Event {
  const Word5LetterRemoved();
}

class Word5WordSubmitted extends Word5Event {
  const Word5WordSubmitted();
}

class Word5AutoSubmit extends Word5Event {
  const Word5AutoSubmit();
}

class Word5GameReset extends Word5Event {
  const Word5GameReset();
}

class Word5HintUsed extends Word5Event {
  final String hintType;

  const Word5HintUsed(this.hintType);

  @override
  List<Object?> get props => [hintType];
}

// States
abstract class Word5State extends Equatable {
  const Word5State();

  @override
  List<Object?> get props => [];
}

class Word5Initial extends Word5State {
  const Word5Initial();
}

class Word5Loading extends Word5State {
  const Word5Loading();
}

class Word5GameInProgress extends Word5State {
  final GameSession session;
  final List<GameAttempt> attempts;
  final GameAttempt currentAttempt;
  final Map<String, LetterState> keyboardState;
  final String? errorMessage;
  final bool isChecking;

  const Word5GameInProgress({
    required this.session,
    required this.attempts,
    required this.currentAttempt,
    required this.keyboardState,
    this.errorMessage,
    this.isChecking = false,
  });

  Word5GameInProgress copyWith({
    GameSession? session,
    List<GameAttempt>? attempts,
    GameAttempt? currentAttempt,
    Map<String, LetterState>? keyboardState,
    String? errorMessage,
    bool? isChecking,
  }) {
    return Word5GameInProgress(
      session: session ?? this.session,
      attempts: attempts ?? this.attempts,
      currentAttempt: currentAttempt ?? this.currentAttempt,
      keyboardState: keyboardState ?? this.keyboardState,
      errorMessage: errorMessage,
      isChecking: isChecking ?? this.isChecking,
    );
  }

  @override
  List<Object?> get props => [
        session,
        attempts,
        currentAttempt,
        keyboardState,
        errorMessage,
        isChecking,
      ];
}

class Word5GameWon extends Word5State {
  final GameSession session;
  final List<GameAttempt> attempts;
  final int coinsAwarded;
  final int streakAfter;

  const Word5GameWon({
    required this.session,
    required this.attempts,
    required this.coinsAwarded,
    required this.streakAfter,
  });

  @override
  List<Object?> get props => [session, attempts, coinsAwarded, streakAfter];
}

class Word5GameLost extends Word5State {
  final GameSession session;
  final List<GameAttempt> attempts;
  final String solution;

  const Word5GameLost({
    required this.session,
    required this.attempts,
    required this.solution,
  });

  @override
  List<Object?> get props => [session, attempts, solution];
}

class Word5Error extends Word5State {
  final String message;

  const Word5Error(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class Word5Bloc extends Bloc<Word5Event, Word5State> {
  final DailyWordService _dailyWordService = DailyWordService();
  final DictionaryRepository _dictionaryRepo = DictionaryRepository();

  Word5Bloc() : super(const Word5Initial()) {
    on<Word5GameStarted>(_onGameStarted);
    on<Word5LetterAdded>(_onLetterAdded);
    on<Word5LetterRemoved>(_onLetterRemoved);
    on<Word5WordSubmitted>(_onWordSubmitted);
    on<Word5AutoSubmit>(_onAutoSubmit);
    on<Word5GameReset>(_onGameReset);
    on<Word5HintUsed>(_onHintUsed);
  }

  void _onGameStarted(Word5GameStarted event, Emitter<Word5State> emit) async {
    emit(const Word5Loading());

    try {
      // Получаем слово дня
      final dailyWordData = await _dailyWordService.getDailyWord(
        event.locale,
        DateTime.now(),
      );

      final session = GameSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        mode: event.mode,
        locale: event.locale,
        dateUtc: dailyWordData.date.toIso8601String().split('T')[0],
        seed: dailyWordData.seed,
        solutionHash: dailyWordData.solutionHash,
        solution: dailyWordData.word,
        startedAt: DateTime.now(),
      );

      final currentAttempt = GameAttempt(
        letters: List.generate(5, (index) => const Letter(character: '')),
        timestamp: DateTime.now(),
      );

      emit(Word5GameInProgress(
        session: session,
        attempts: [],
        currentAttempt: currentAttempt,
        keyboardState: {},
      ));
    } catch (e) {
      emit(Word5Error('Ошибка запуска игры: $e'));
    }
  }

  void _onLetterAdded(Word5LetterAdded event, Emitter<Word5State> emit) {
    print('_onLetterAdded вызван с буквой: "${event.letter}"');
    if (state is! Word5GameInProgress) {
      print('Состояние не Word5GameInProgress: ${state.runtimeType}');
      return;
    }

    final currentState = state as Word5GameInProgress;
    final currentWord = currentState.currentAttempt.word;
    print('Текущее слово до добавления: "$currentWord"');

    if (currentWord.length >= 5) {
      print('Слово уже содержит 5 букв, игнорируем');
      return; // Максимум 5 букв
    }

    final newLetters = List<Letter>.from(currentState.currentAttempt.letters);
    newLetters[currentWord.length] = Letter(character: event.letter.toUpperCase());

    final newAttempt = currentState.currentAttempt.copyWith(
      letters: newLetters,
    );

    emit(currentState.copyWith(
      currentAttempt: newAttempt,
      errorMessage: null,
    ));

    // Автоматически проверяем слово, если введено 5 букв
    if (newAttempt.word.length == 5) {
      print('Слово завершено, планируем автоматическую отправку через 500ms');
      // Добавляем событие автоматической проверки с задержкой
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!isClosed) {
          print('Отправляем Word5AutoSubmit');
          add(const Word5AutoSubmit());
        } else {
          print('BLoC закрыт, не отправляем Word5AutoSubmit');
        }
      });
    }
  }

  void _onLetterRemoved(Word5LetterRemoved event, Emitter<Word5State> emit) {
    if (state is! Word5GameInProgress) return;

    final currentState = state as Word5GameInProgress;
    final currentWord = currentState.currentAttempt.word;

    if (currentWord.isEmpty) return;

    final newLetters = List<Letter>.from(currentState.currentAttempt.letters);
    newLetters[currentWord.length - 1] = const Letter(character: '');

    final newAttempt = currentState.currentAttempt.copyWith(
      letters: newLetters,
    );

    emit(currentState.copyWith(
      currentAttempt: newAttempt,
      errorMessage: null,
    ));
  }

  void _onWordSubmitted(Word5WordSubmitted event, Emitter<Word5State> emit) async {
    if (state is! Word5GameInProgress) return;

    final currentState = state as Word5GameInProgress;
    final currentWord = currentState.currentAttempt.word;

    if (currentWord.length != 5) {
      emit(currentState.copyWith(errorMessage: 'Слово должно содержать ровно 5 букв'));
      return;
    }

    // Проверяем слово в словаре
    final isValid = await _dictionaryRepo.isValidWord(currentWord, currentState.session.locale);
    if (!isValid) {
      // Проверяем, что именно не так со словом
      if (currentWord.length != 5) {
        emit(currentState.copyWith(errorMessage: 'Слово должно содержать ровно 5 букв'));
      } else if (!RegExp(r'^[А-ЯЁа-яё]+$').hasMatch(currentWord)) {
        emit(currentState.copyWith(errorMessage: 'Слово должно содержать только русские буквы'));
      } else if (!RegExp(r'[АЕЁИОУЫЭЮЯ]').hasMatch(currentWord.toUpperCase())) {
        emit(currentState.copyWith(errorMessage: 'Слово должно содержать хотя бы одну гласную'));
      } else {
        emit(currentState.copyWith(errorMessage: 'Слово не найдено в словаре. Попробуйте другое слово.'));
      }
      return;
    }

    emit(currentState.copyWith(isChecking: true));

    try {
      // Оцениваем слово
      final evaluation = WordEvaluator.evaluate(
        currentState.session.solution,
        currentWord,
      );

      // Обновляем состояние букв
      final evaluatedLetters = List<Letter>.generate(5, (index) {
        return currentState.currentAttempt.letters[index].copyWith(
          state: evaluation[index],
        );
      });

      final evaluatedAttempt = currentState.currentAttempt.copyWith(
        letters: evaluatedLetters,
        isSubmitted: true,
        isEvaluated: true,
      );

      // Обновляем состояние клавиатуры
      final newKeyboardState = Map<String, LetterState>.from(currentState.keyboardState);
      for (int i = 0; i < 5; i++) {
        final letter = currentWord[i];
        final currentState = newKeyboardState[letter];
        final newState = evaluation[i];

        // Обновляем только если новое состояние лучше
        if (currentState == null || _isBetterState(newState, currentState)) {
          newKeyboardState[letter] = newState;
        }
      }

      final newAttempts = [...currentState.attempts, evaluatedAttempt];

      // Проверяем результат
      if (currentWord == currentState.session.solution) {
        // Победа!
        final coinsAwarded = WordEvaluator.calculateReward(
          newAttempts.length,
          currentState.session.mode.baseReward,
          currentState.session.streakAfter,
        );

        final wonSession = currentState.session.copyWith(
          status: GameStatus.won,
          endedAt: DateTime.now(),
          coinsAwarded: coinsAwarded,
          attempts: newAttempts,
        );

        emit(Word5GameWon(
          session: wonSession,
          attempts: newAttempts,
          coinsAwarded: coinsAwarded,
          streakAfter: currentState.session.streakAfter + 1,
        ));
      } else if (newAttempts.length >= 6) {
        // Поражение
        final lostSession = currentState.session.copyWith(
          status: GameStatus.lost,
          endedAt: DateTime.now(),
          attempts: newAttempts,
        );

        emit(Word5GameLost(
          session: lostSession,
          attempts: newAttempts,
          solution: currentState.session.solution,
        ));
      } else {
        // Продолжаем игру
        final nextAttempt = GameAttempt(
          letters: List.generate(5, (index) => const Letter(character: '')),
          timestamp: DateTime.now(),
        );

        emit(currentState.copyWith(
          attempts: newAttempts,
          currentAttempt: nextAttempt,
          keyboardState: newKeyboardState,
          isChecking: false,
        ));
      }
    } catch (e) {
      emit(currentState.copyWith(
        errorMessage: 'Ошибка проверки слова: $e',
        isChecking: false,
      ));
    }
  }

  void _onAutoSubmit(Word5AutoSubmit event, Emitter<Word5State> emit) async {
    print('_onAutoSubmit вызван');
    if (state is! Word5GameInProgress) {
      print('Состояние не Word5GameInProgress: ${state.runtimeType}');
      return;
    }

    final currentState = state as Word5GameInProgress;
    final currentWord = currentState.currentAttempt.word;
    print('Текущее слово: "$currentWord"');

    if (currentWord.length != 5) {
      print('Слово не содержит 5 букв: "$currentWord" (${currentWord.length})');
      emit(currentState.copyWith(errorMessage: 'Слово должно содержать ровно 5 букв'));
      return;
    }

    print('Проверяем слово в словаре: "$currentWord"');
    // Проверяем слово в словаре
    final isValid = await _dictionaryRepo.isValidWord(currentWord, currentState.session.locale);
    print('Результат проверки слова: $isValid');
    if (!isValid) {
      // Проверяем, что именно не так со словом
      if (currentWord.length != 5) {
        emit(currentState.copyWith(errorMessage: 'Слово должно содержать ровно 5 букв'));
      } else if (!RegExp(r'^[А-ЯЁа-яё]+$').hasMatch(currentWord)) {
        emit(currentState.copyWith(errorMessage: 'Слово должно содержать только русские буквы'));
      } else if (!RegExp(r'[АЕЁИОУЫЭЮЯ]').hasMatch(currentWord.toUpperCase())) {
        emit(currentState.copyWith(errorMessage: 'Слово должно содержать хотя бы одну гласную'));
      } else {
        emit(currentState.copyWith(errorMessage: 'Слово не найдено в словаре. Попробуйте другое слово.'));
      }
      return;
    }

    emit(currentState.copyWith(isChecking: true));
    print('Начинаем оценку слова: "$currentWord" против решения: "${currentState.session.solution}"');

    try {
      // Оцениваем слово
      final evaluationStates = WordEvaluator.evaluate(
        currentState.session.solution,
        currentWord,
      );
      print('Получены состояния оценки: $evaluationStates');

      // Преобразуем состояния в Letter объекты
      final evaluation = evaluationStates.asMap().entries.map((entry) {
        final index = entry.key;
        final state = entry.value;
        return Letter(
          character: currentWord[index].toUpperCase(),
          state: state,
        );
      }).toList();

      // Создаем новую попытку с оценкой
      final newAttempt = currentState.currentAttempt.copyWith(
        letters: evaluation,
        isSubmitted: true,
        isEvaluated: true,
        timestamp: DateTime.now(),
      );
      print('Создана новая попытка: $newAttempt');

      // Обновляем состояние клавиатуры
      final newKeyboardState = Map<String, LetterState>.from(currentState.keyboardState);
      for (int i = 0; i < evaluation.length; i++) {
        final letter = currentWord[i].toUpperCase();
        final state = evaluation[i].state;
        
        // Обновляем состояние клавиши только если новое состояние "лучше"
        if (newKeyboardState[letter] == null || 
            _isBetterState(state, newKeyboardState[letter]!)) {
          newKeyboardState[letter] = state;
        }
      }

      // Добавляем попытку в список
      final newAttempts = List<GameAttempt>.from(currentState.attempts);
      newAttempts.add(newAttempt);
      print('Добавлена попытка. Всего попыток: ${newAttempts.length}');

      // Проверяем результат
      final isWin = evaluation.every((letter) => letter.state == LetterState.correct);
      final isLose = newAttempts.length >= 6 && !isWin;
      print('Проверка результата: isWin=$isWin, isLose=$isLose');
      print('Состояния букв: ${evaluation.map((l) => l.state).toList()}');
      print('Все ли буквы правильные: ${evaluation.every((letter) => letter.state == LetterState.correct)}');

      if (isWin) {
        // Победа!
        print('ПОБЕДА! Слово угадано!');
        final coinsAwarded = _calculateCoins(newAttempts.length);
        final wonSession = currentState.session.copyWith(
          status: GameStatus.won,
          endedAt: DateTime.now(),
          attempts: newAttempts,
        );

        emit(Word5GameWon(
          session: wonSession,
          attempts: newAttempts,
          coinsAwarded: coinsAwarded,
          streakAfter: 1, // TODO: Получить из хранилища
        ));
      } else if (isLose) {
        // Поражение
        print('ПОРАЖЕНИЕ! Игра окончена!');
        final lostSession = currentState.session.copyWith(
          status: GameStatus.lost,
          endedAt: DateTime.now(),
          attempts: newAttempts,
        );

        emit(Word5GameLost(
          session: lostSession,
          attempts: newAttempts,
          solution: currentState.session.solution,
        ));
      } else {
        // Продолжаем игру
        print('Продолжаем игру. Создаем следующую попытку.');
        final nextAttempt = GameAttempt(
          letters: List.generate(5, (index) => const Letter(character: '')),
          timestamp: DateTime.now(),
        );

        emit(currentState.copyWith(
          attempts: newAttempts,
          currentAttempt: nextAttempt,
          keyboardState: newKeyboardState,
          isChecking: false,
        ));
      }
    } catch (e) {
      print('ОШИБКА при обработке слова: $e');
      emit(currentState.copyWith(
        errorMessage: 'Ошибка проверки слова: $e',
        isChecking: false,
      ));
    }
  }

  void _onGameReset(Word5GameReset event, Emitter<Word5State> emit) {
    emit(const Word5Initial());
  }

  void _onHintUsed(Word5HintUsed event, Emitter<Word5State> emit) {
    // TODO: Реализовать подсказки
    if (state is Word5GameInProgress) {
      emit((state as Word5GameInProgress).copyWith(
        errorMessage: 'Подсказки пока не реализованы',
      ));
    }
  }

  bool _isBetterState(LetterState newState, LetterState currentState) {
    // correct > present > absent
    if (newState == LetterState.correct) return true;
    if (newState == LetterState.present && currentState == LetterState.absent) return true;
    return false;
  }

  /// Вычисляет количество монет за победу в зависимости от количества попыток
  int _calculateCoins(int attempts) {
    // Больше монет за меньшее количество попыток
    switch (attempts) {
      case 1:
        return 100; // Идеальная игра
      case 2:
        return 80;
      case 3:
        return 60;
      case 4:
        return 40;
      case 5:
        return 20;
      case 6:
        return 10; // Едва уложился
      default:
        return 0;
    }
  }
}
