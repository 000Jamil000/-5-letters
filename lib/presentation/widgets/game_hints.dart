import 'package:flutter/material.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/entities/game_mode.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

class GameHints extends StatelessWidget {
  final GameSession session;
  final Function(String) onHintUsed;

  const GameHints({
    super.key,
    required this.session,
    required this.onHintUsed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Подсказки',
            style: AppTextStyles.titleSmall,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildHintButton(
                  'Открыть букву',
                  '${AppConstants.hintCost} коинов',
                  Icons.visibility,
                  () => onHintUsed('reveal_letter'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildHintButton(
                  'Проверить букву',
                  '${AppConstants.hintCost ~/ 2} коинов',
                  Icons.help_outline,
                  () => onHintUsed('check_letter'),
                ),
              ),
            ],
          ),
          if (session.mode.type == GameModeType.infinite) ...[
            const SizedBox(height: 8),
            _buildHintButton(
              'Дополнительная попытка',
              '${AppConstants.extraAttemptCost} коинов',
              Icons.add_circle_outline,
              () => onHintUsed('extra_attempt'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHintButton(
    String title,
    String cost,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.border,
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              cost,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
