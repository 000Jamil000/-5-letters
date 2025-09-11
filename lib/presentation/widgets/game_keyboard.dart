import 'package:flutter/material.dart';
import '../../domain/entities/letter_state.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class GameKeyboard extends StatelessWidget {
  final Map<String, LetterState> keyboardState;
  final Function(String) onLetterPressed;
  final VoidCallback onBackspacePressed;
  final VoidCallback onEnterPressed;

  const GameKeyboard({
    super.key,
    required this.keyboardState,
    required this.onLetterPressed,
    required this.onBackspacePressed,
    required this.onEnterPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildKeyboardRow(['Й', 'Ц', 'У', 'К', 'Е', 'Н', 'Г', 'Ш', 'Щ', 'З', 'Х', 'Ъ']),
        const SizedBox(height: 8),
        _buildKeyboardRow(['Ф', 'Ы', 'В', 'А', 'П', 'Р', 'О', 'Л', 'Д', 'Ж', 'Э']),
        const SizedBox(height: 8),
        _buildKeyboardRow(['Я', 'Ч', 'С', 'М', 'И', 'Т', 'Ь', 'Б', 'Ю']),
        const SizedBox(height: 8),
        _buildActionRow(),
      ],
    );
  }

  Widget _buildKeyboardRow(List<String> letters) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: letters.map((letter) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            child: _buildKey(letter),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            child: _buildActionKey(
              '⌫',
              onBackspacePressed,
              AppColors.keyboardKey,
              AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKey(String letter) {
    final state = keyboardState[letter] ?? LetterState.empty;
    
    return GestureDetector(
      onTap: () => onLetterPressed(letter),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: _getKeyColor(state),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: _getKeyBorderColor(state),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: Text(
            letter,
            style: AppTextStyles.keyboardLetter.copyWith(
              color: _getKeyTextColor(state),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionKey(
    String text,
    VoidCallback onPressed,
    Color backgroundColor,
    Color textColor,
  ) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: AppTextStyles.keyboardLetterSmall.copyWith(
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  Color _getKeyColor(LetterState state) {
    switch (state) {
      case LetterState.correct:
        return AppColors.correct;
      case LetterState.present:
        return AppColors.present;
      case LetterState.absent:
        return AppColors.absent;
      case LetterState.empty:
        return AppColors.keyboardKey;
    }
  }

  Color _getKeyBorderColor(LetterState state) {
    if (state == LetterState.empty) {
      return AppColors.border;
    }
    return _getKeyColor(state);
  }

  Color _getKeyTextColor(LetterState state) {
    if (state == LetterState.empty) {
      return AppColors.textPrimary;
    }
    return AppColors.surface;
  }
}
