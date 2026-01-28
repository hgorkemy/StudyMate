import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/colors.dart';
import '../../../data/models/user_stats.dart';
import '../../../data/models/badge.dart';

/// Provider for user stats
final userStatsProvider = Provider<UserStats>((ref) {
  final box = Hive.box<UserStats>(AppConstants.statsBox);
  var stats = box.get('user_stats');
  if (stats == null) {
    stats = UserStats(id: 'user_stats');
    box.put('user_stats', stats);
  }
  return stats;
});

/// Statistics screen showing user progress
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(userStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('İstatistikler'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        children: [
          // Level card
          _LevelCard(stats: stats),

          const SizedBox(height: AppConstants.paddingL),

          // Stats grid
          Text(
            'Genel Bakış',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppConstants.paddingS,
            crossAxisSpacing: AppConstants.paddingS,
            childAspectRatio: 1.5,
            children: [
              _StatCard(
                icon: Icons.timer,
                value: stats.formattedStudyTime,
                label: 'Toplam Çalışma',
                color: AppColors.primary,
              ),
              _StatCard(
                icon: Icons.local_fire_department,
                value: '${stats.currentStreak} gün',
                label: 'Mevcut Seri',
                color: AppColors.secondary,
              ),
              _StatCard(
                icon: Icons.quiz,
                value: '${stats.totalQuizzesTaken}',
                label: 'Quiz Tamamlandı',
                color: AppColors.success,
              ),
              _StatCard(
                icon: Icons.check_circle,
                value: '${(stats.quizSuccessRate * 100).toInt()}%',
                label: 'Başarı Oranı',
                color: AppColors.warning,
              ),
            ],
          ),

          const SizedBox(height: AppConstants.paddingL),

          // Detailed stats
          Text(
            'Detaylı İstatistikler',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),

          Card(
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.help_outline,
                  label: 'Toplam Soru Cevaplandı',
                  value: '${stats.totalQuestionsAnswered}',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.check,
                  label: 'Doğru Cevaplar',
                  value: '${stats.totalCorrectAnswers}',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.access_time,
                  label: 'Pomodoro Seansları',
                  value: '${stats.totalPomodoroSessions}',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.style,
                  label: 'Flashcard İncelendi',
                  value: '${stats.totalFlashcardsReviewed}',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.emoji_events,
                  label: 'En Uzun Seri',
                  value: '${stats.longestStreak} gün',
                ),
              ],
            ),
          ),

          const SizedBox(height: AppConstants.paddingL),

          // Badges section
          Text(
            'Rozetler',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),

          _BadgesGrid(earnedBadgeIds: stats.earnedBadgeIds),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final UserStats stats;

  const _LevelCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          gradient: AppColors.primaryGradient,
        ),
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          children: [
            Row(
              children: [
                // Level badge
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${stats.level}',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Level ${stats.level}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        '${stats.totalLevelPoints} Puan',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingM),
            // XP progress
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sonraki level',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                    Text(
                      '${stats.pointsInCurrentLevel} / ${AppConstants.pointsPerLevel} Puan',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.paddingXS),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                  child: LinearProgressIndicator(
                    value: stats.levelProgress,
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: AppConstants.paddingM),
          Expanded(child: Text(label)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}

class _BadgesGrid extends StatelessWidget {
  final List<String> earnedBadgeIds;

  const _BadgesGrid({required this.earnedBadgeIds});

  @override
  Widget build(BuildContext context) {
    final allBadges = Badge.defaultBadges;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: AppConstants.paddingS,
        crossAxisSpacing: AppConstants.paddingS,
      ),
      itemCount: allBadges.length,
      itemBuilder: (context, index) {
        final badge = allBadges[index];
        final isEarned = earnedBadgeIds.contains(badge.id);

        return Tooltip(
          message: '${badge.name}\n${badge.description}',
          child: Container(
            decoration: BoxDecoration(
              color: isEarned
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
              border: isEarned
                  ? Border.all(color: AppColors.primary, width: 2)
                  : null,
            ),
            child: Center(
              child: Text(
                badge.icon,
                style: TextStyle(
                  fontSize: 28,
                  color: isEarned ? null : Colors.grey,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
