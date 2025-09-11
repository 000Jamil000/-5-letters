import 'package:flutter/material.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/entities/game_mode.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class GameHeader extends StatelessWidget {
  final GameSession session;

  const GameHeader({
    super.key,
    required this.session,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildModeInfo(),
          _buildStreakInfo(),
          _buildDateInfo(),
        ],
      ),
    );
  }

  Widget _buildModeInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _getModeTitle(),
          style: AppTextStyles.titleMedium,
        ),
        if (session.isHardMode)
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.warning,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'ХАРД',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.surface,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStreakInfo() {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_fire_department,
              color: AppColors.warning,
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              '${session.streakAfter}',
              style: AppTextStyles.titleMedium.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Text(
          'стрик',
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  Widget _buildDateInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          _formatDate(session.dateUtc),
          style: AppTextStyles.titleMedium,
        ),
        Text(
          _getTimeRemaining(),
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  String _getModeTitle() {
    switch (session.mode.type) {
      case GameModeType.daily:
        return 'Слово дня';
      case GameModeType.infinite:
        return 'Бесконечный';
      case GameModeType.challenge:
        return 'Челлендж';
    }
  }

  String _formatDate(String dateUtc) {
    try {
      final date = DateTime.parse(dateUtc);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final gameDate = DateTime(date.year, date.month, date.day);
      
      if (gameDate == today) {
        return 'Сегодня';
      } else if (gameDate == today.subtract(const Duration(days: 1))) {
        return 'Вчера';
      } else if (gameDate == today.add(const Duration(days: 1))) {
        return 'Завтра';
      } else {
        return '${date.day}.${date.month}';
      }
    } catch (e) {
      return dateUtc;
    }
  }

  String _getTimeRemaining() {
    try {
      final now = DateTime.now();
      final tomorrow = DateTime(now.year, now.month, now.day + 1);
      final remaining = tomorrow.difference(now);
      
      final hours = remaining.inHours;
      final minutes = remaining.inMinutes % 60;
      
      if (hours > 0) {
        return '${hours}ч ${minutes}м';
      } else {
        return '${minutes}м';
      }
    } catch (e) {
      return '';
    }
  }
}
