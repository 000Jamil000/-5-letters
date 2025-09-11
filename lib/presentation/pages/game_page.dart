import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/word5_bloc.dart';
import '../widgets/game_grid.dart';
import '../widgets/game_keyboard.dart';
import '../widgets/game_header.dart';
import '../widgets/game_hints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../domain/entities/game_mode.dart';
import '../../domain/entities/game_stats.dart';
import 'stats_page.dart';
import 'settings_page.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          '5 букв',
          style: AppTextStyles.headlineMedium,
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () => _navigateToStats(context),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => _showHelpDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _navigateToSettings(context),
          ),
        ],
      ),
      body: BlocConsumer<Word5Bloc, Word5State>(
        listener: (context, state) {
          if (state is Word5Error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is Word5GameWon) {
            _showWinDialog(context, state);
          } else if (state is Word5GameLost) {
            _showLoseDialog(context, state);
          }
        },
        builder: (context, state) {
          if (state is Word5Initial) {
            return _buildStartScreen(context);
          } else if (state is Word5Loading) {
            return _buildLoadingScreen();
          } else if (state is Word5GameInProgress) {
            return _buildGameScreen(context, state);
          } else if (state is Word5GameWon) {
            return _buildWinScreen(context, state);
          } else if (state is Word5GameLost) {
            return _buildLoseScreen(context, state);
          } else {
            return _buildErrorScreen(context, state as Word5Error);
          }
        },
      ),
    );
  }

  Widget _buildStartScreen(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.games,
            size: 80,
            color: AppColors.primary,
          ),
          const SizedBox(height: 24),
          Text(
            'Добро пожаловать в игру "5 букв"!',
            style: AppTextStyles.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Отгадайте слово из 5 букв за 6 попыток',
            style: AppTextStyles.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              context.read<Word5Bloc>().add(
                Word5GameStarted(
                  mode: const GameMode(
                    type: GameModeType.daily,
                    name: 'Слово дня',
                    description: 'Одно слово на день',
                  ),
                  locale: 'ru',
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Начать игру',
              style: AppTextStyles.buttonLarge,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildGameScreen(BuildContext context, Word5GameInProgress state) {
    return Column(
      children: [
        GameHeader(session: state.session),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Expanded(
                  flex: 3,
                  child: GameGrid(
                    attempts: state.attempts,
                    currentAttempt: state.currentAttempt,
                    isChecking: state.isChecking,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  flex: 2,
                  child: GameKeyboard(
                    keyboardState: state.keyboardState,
                    onLetterPressed: (letter) {
                      context.read<Word5Bloc>().add(Word5LetterAdded(letter));
                    },
                    onBackspacePressed: () {
                      context.read<Word5Bloc>().add(const Word5LetterRemoved());
                    },
                    onEnterPressed: () {
                      // Больше не используется - автоматическая проверка
                    },
                  ),
                ),
                const SizedBox(height: 16),
                GameHints(
                  session: state.session,
                  onHintUsed: (hintType) {
                    context.read<Word5Bloc>().add(Word5HintUsed(hintType));
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWinScreen(BuildContext context, Word5GameWon state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.celebration,
            size: 80,
            color: AppColors.success,
          ),
          const SizedBox(height: 24),
          Text(
            'Поздравляем!',
            style: AppTextStyles.displayMedium.copyWith(
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Вы отгадали слово за ${state.attempts.length} попыток',
            style: AppTextStyles.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Получено коинов: ${state.coinsAwarded}',
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () {
                  context.read<Word5Bloc>().add(const Word5GameReset());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.surface,
                ),
                child: const Text('Новая игра'),
              ),
              ElevatedButton(
                onPressed: () => _shareResult(context, state),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                ),
                child: const Text('Поделиться'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoseScreen(BuildContext context, Word5GameLost state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sentiment_dissatisfied,
            size: 80,
            color: AppColors.error,
          ),
          const SizedBox(height: 24),
          Text(
            'Игра окончена',
            style: AppTextStyles.displayMedium.copyWith(
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Правильное слово: ${state.solution}',
            style: AppTextStyles.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              context.read<Word5Bloc>().add(const Word5GameReset());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.surface,
            ),
            child: const Text('Попробовать снова'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorScreen(BuildContext context, Word5Error state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: AppColors.error,
          ),
          const SizedBox(height: 24),
          Text(
            'Произошла ошибка',
            style: AppTextStyles.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            state.message,
            style: AppTextStyles.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              context.read<Word5Bloc>().add(const Word5GameReset());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.surface,
            ),
            child: const Text('Попробовать снова'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Правила игры'),
        content: const Text(
          '• Отгадайте слово из 5 букв за 6 попыток\n'
          '• Зеленый цвет - буква на правильном месте\n'
          '• Желтый цвет - буква есть в слове, но в другом месте\n'
          '• Серый цвет - буквы нет в слове\n'
          '• Каждое слово должно существовать в словаре',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SettingsPage(),
      ),
    );
  }

  void _navigateToStats(BuildContext context) {
    // TODO: Получить реальную статистику из BLoC
    final mockStats = GameStats(
      currentStreak: 5,
      bestStreak: 12,
      totalPlayed: 25,
      totalWon: 20,
      winRate: 0.8,
      distribution: {1: 1, 2: 3, 3: 8, 4: 5, 5: 2, 6: 1},
      lastPlayed: DateTime.now(),
      totalCoinsEarned: 500,
      gamesToday: 1,
      maxGamesToday: 1,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => StatsPage(stats: mockStats),
      ),
    );
  }

  void _showWinDialog(BuildContext context, Word5GameWon state) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Поздравляем!'),
        content: Text('Вы выиграли! Получено коинов: ${state.coinsAwarded}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отлично!'),
          ),
        ],
      ),
    );
  }

  void _showLoseDialog(BuildContext context, Word5GameLost state) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Игра окончена'),
        content: Text('Правильное слово: ${state.solution}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  void _shareResult(BuildContext context, Word5GameWon state) {
    // TODO: Реализовать шаринг результата
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Функция шаринга будет добавлена позже'),
      ),
    );
  }
}
