import 'package:flutter/material.dart';
import '../../domain/entities/game_attempt.dart';
import '../../domain/entities/letter_state.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

class GameGrid extends StatefulWidget {
  final List<GameAttempt> attempts;
  final GameAttempt currentAttempt;
  final bool isChecking;

  const GameGrid({
    super.key,
    required this.attempts,
    required this.currentAttempt,
    this.isChecking = false,
  });

  @override
  State<GameGrid> createState() => _GameGridState();
}

class _GameGridState extends State<GameGrid>
    with TickerProviderStateMixin {
  late AnimationController _flipController;
  late AnimationController _shakeController;
  late Animation<double> _flipAnimation;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: AppConstants.flipAnimationDuration,
      vsync: this,
    );
    _shakeController = AnimationController(
      duration: AppConstants.shakeAnimationDuration,
      vsync: this,
    );

    _flipAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOut,
    ));

    _shakeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticIn,
    ));
  }

  @override
  void dispose() {
    _flipController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(GameGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Анимация переворота при проверке слова
    if (widget.isChecking && !oldWidget.isChecking) {
      _flipController.forward();
    }
    
    // Анимация тряски при ошибке
    if (widget.currentAttempt.letters.any((l) => l.isAnimating) &&
        !oldWidget.currentAttempt.letters.any((l) => l.isAnimating)) {
      _shakeController.forward().then((_) {
        _shakeController.reset();
      });
    }

    // Анимация при автоматической проверке (когда слово заполнено)
    final currentWord = widget.currentAttempt.word;
    final oldWord = oldWidget.currentAttempt.word;
    if (currentWord.length == 5 && oldWord.length < 5) {
      // Небольшая задержка перед анимацией переворота
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          _flipController.forward();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Container(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: List.generate(AppConstants.maxAttempts, (rowIndex) {
              return Expanded(
                child: Row(
                  children: List.generate(AppConstants.wordLength, (colIndex) {
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(2.0),
                        child: _buildLetterTile(rowIndex, colIndex),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildLetterTile(int rowIndex, int colIndex) {
    final isCurrentRow = rowIndex == widget.attempts.length;
    final isCompletedRow = rowIndex < widget.attempts.length;
    
    Letter letter;
    bool shouldAnimate = false;
    
    if (isCompletedRow) {
      letter = widget.attempts[rowIndex].letters[colIndex];
    } else if (isCurrentRow) {
      letter = widget.currentAttempt.letters[colIndex];
      shouldAnimate = widget.isChecking;
    } else {
      letter = const Letter(character: '');
    }

    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: shouldAnimate
              ? Offset(_shakeAnimation.value * 10 * (colIndex % 2 == 0 ? 1 : -1), 0)
              : Offset.zero,
          child: _buildTile(letter, shouldAnimate),
        );
      },
    );
  }

  Widget _buildTile(Letter letter, bool shouldAnimate) {
    return AnimatedBuilder(
      animation: _flipAnimation,
      builder: (context, child) {
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(shouldAnimate ? _flipAnimation.value * 3.14159 : 0),
          child: Container(
            decoration: BoxDecoration(
              color: _getTileColor(letter),
              border: Border.all(
                color: _getBorderColor(letter),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                letter.character,
                style: AppTextStyles.gameLetter.copyWith(
                  color: _getTextColor(letter),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getTileColor(Letter letter) {
    switch (letter.state) {
      case LetterState.correct:
        return AppColors.correct;
      case LetterState.present:
        return AppColors.present;
      case LetterState.absent:
        return AppColors.absent;
      case LetterState.empty:
        return AppColors.surface;
    }
  }

  Color _getBorderColor(Letter letter) {
    if (letter.state == LetterState.empty) {
      return AppColors.border;
    }
    return _getTileColor(letter);
  }

  Color _getTextColor(Letter letter) {
    if (letter.state == LetterState.empty) {
      return AppColors.textPrimary;
    }
    return AppColors.surface;
  }
}
