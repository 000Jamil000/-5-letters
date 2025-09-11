import 'package:flutter/material.dart';
import '../../domain/entities/game_stats.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class StatsPage extends StatelessWidget {
  final GameStats stats;

  const StatsPage({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Статистика',
          style: AppTextStyles.headlineMedium,
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatsCard(),
            const SizedBox(height: 24),
            _buildStreakCard(),
            const SizedBox(height: 24),
            _buildDistributionCard(),
            const SizedBox(height: 24),
            _buildAchievementsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Общая статистика',
              style: AppTextStyles.headlineSmall,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Игр сыграно',
                    '${stats.totalPlayed}',
                    Icons.games,
                    AppColors.primary,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Побед',
                    '${stats.totalWon}',
                    Icons.emoji_events,
                    AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Процент побед',
                    '${(stats.winRate * 100).toStringAsFixed(1)}%',
                    Icons.trending_up,
                    AppColors.warning,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Коинов заработано',
                    '${stats.totalCoinsEarned}',
                    Icons.monetization_on,
                    AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Стрики',
              style: AppTextStyles.headlineSmall,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Текущий стрик',
                    '${stats.currentStreak}',
                    Icons.local_fire_department,
                    AppColors.warning,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Лучший стрик',
                    '${stats.bestStreak}',
                    Icons.star,
                    AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (stats.currentStreak > 0)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.local_fire_department,
                      color: AppColors.warning,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Отличная работа! Продолжайте в том же духе!',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDistributionCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Распределение попыток',
              style: AppTextStyles.headlineSmall,
            ),
            const SizedBox(height: 16),
            ...List.generate(6, (index) {
              final attempts = index + 1;
              final count = stats.distribution[attempts] ?? 0;
              final percentage = stats.totalPlayed > 0 
                  ? (count / stats.totalPlayed * 100).toStringAsFixed(1)
                  : '0.0';
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      child: Text(
                        '$attempts',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: stats.totalPlayed > 0 ? count / stats.totalPlayed : 0,
                        backgroundColor: AppColors.surfaceVariant,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getAttemptColor(attempts),
                        ),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '$count',
                        style: AppTextStyles.bodyMedium,
                        textAlign: TextAlign.right,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 35,
                      child: Text(
                        '$percentage%',
                        style: AppTextStyles.caption,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Достижения',
              style: AppTextStyles.headlineSmall,
            ),
            const SizedBox(height: 16),
            _buildAchievement(
              'Первая победа',
              'Выиграйте первую игру',
              Icons.emoji_events,
              stats.totalWon > 0,
            ),
            _buildAchievement(
              'Стрик 3 дня',
              'Выиграйте 3 дня подряд',
              Icons.local_fire_department,
              stats.bestStreak >= 3,
            ),
            _buildAchievement(
              'Стрик 7 дней',
              'Выиграйте неделю подряд',
              Icons.star,
              stats.bestStreak >= 7,
            ),
            _buildAchievement(
              'Стрик 30 дней',
              'Выиграйте месяц подряд',
              Icons.diamond,
              stats.bestStreak >= 30,
            ),
            _buildAchievement(
              '100 игр',
              'Сыграйте 100 игр',
              Icons.games,
              stats.totalPlayed >= 100,
            ),
            _buildAchievement(
              '1000 коинов',
              'Заработайте 1000 коинов',
              Icons.monetization_on,
              stats.totalCoinsEarned >= 1000,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTextStyles.headlineMedium.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAchievement(String title, String description, IconData icon, bool unlocked) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: unlocked ? AppColors.success : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              color: unlocked ? AppColors.surface : AppColors.textDisabled,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: unlocked ? AppColors.textPrimary : AppColors.textDisabled,
                  ),
                ),
                Text(
                  description,
                  style: AppTextStyles.caption.copyWith(
                    color: unlocked ? AppColors.textSecondary : AppColors.textDisabled,
                  ),
                ),
              ],
            ),
          ),
          if (unlocked)
            Icon(
              Icons.check_circle,
              color: AppColors.success,
              size: 20,
            ),
        ],
      ),
    );
  }

  Color _getAttemptColor(int attempts) {
    switch (attempts) {
      case 1:
        return AppColors.success;
      case 2:
        return AppColors.success.withOpacity(0.8);
      case 3:
        return AppColors.warning;
      case 4:
        return AppColors.warning.withOpacity(0.8);
      case 5:
        return AppColors.error.withOpacity(0.8);
      case 6:
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }
}
