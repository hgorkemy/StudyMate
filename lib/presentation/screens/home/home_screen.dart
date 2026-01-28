import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_router.dart';
import '../../providers/exam_provider.dart';
import '../../providers/gamification_provider.dart';
import 'widgets/exam_card.dart';

/// Main home screen - simplified without period concept
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examsAsync = ref.watch(allExamsProvider);
    final userStats = ref.watch(userStatsProvider);
    final level = userStats.level;
    final levelProgress = userStats.levelProgress;
    final streak = userStats.currentStreak;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with gradient
          SliverAppBar(
            expandedHeight: 140,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                AppConstants.appName,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: AppConstants.paddingM,
                      right: AppConstants.paddingM,
                      top: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Level indicator (tappable)
                        GestureDetector(
                          onTap: () => _showLevelInfoDialog(context, userStats),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.star, color: Colors.amber, size: 20),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Lv.$level',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Level progress
                              SizedBox(
                                width: 60,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: levelProgress,
                                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                                    minHeight: 6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Streak indicator
                        if (streak > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Text('🔥', style: TextStyle(fontSize: 16)),
                                const SizedBox(width: 4),
                                Text(
                                  '$streak gün',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () => context.goToSettings(),
                tooltip: 'Ayarlar',
              ),
            ],
          ),

          // Content
          SliverPadding(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Quick Actions Row
                _QuickActionsRow(),
                const SizedBox(height: AppConstants.paddingL),

                // Exams Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Derslerim',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    FilledButton.icon(
                      onPressed: () => _showAddExamDialog(context, ref),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Ders Ekle'),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.paddingS),

                // Exams List
                examsAsync.when(
                  data: (exams) {
                    if (exams.isEmpty) {
                      return _buildEmptyState(context, ref);
                    }
                    return Column(
                      children: exams
                          .map((exam) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppConstants.paddingS,
                                ),
                                child: ExamCard(exam: exam),
                              ))
                          .toList(),
                    );
                  },
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (e, s) => Center(
                    child: Text('Hata: $e'),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.goToPomodoro(),
        icon: const Icon(Icons.play_arrow),
        label: const Text('Haydi Derse'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.school_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              'Henüz ders eklemediniz',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              'Sınavlarınızı ekleyerek çalışmaya başlayabilirsiniz',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingL),
            FilledButton.icon(
              onPressed: () => _showAddExamDialog(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('İlk Dersini Ekle'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLevelInfoDialog(BuildContext context, dynamic userStats) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 28),
            const SizedBox(width: 8),
            Text('Seviye ${userStats.level}'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: userStats.levelProgress,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${userStats.pointsInCurrentLevel} / ${AppConstants.pointsPerLevel} puan',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              'Puan Kazanma Yolları',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _buildPointItem(
              context,
              Icons.timer,
              'Pomodoro Seansı',
              '${AppConstants.pointsPerPomodoroSession} puan',
              AppColors.primary,
            ),
            const SizedBox(height: 8),
            _buildPointItem(
              context,
              Icons.check_circle,
              'Quiz Doğru Cevap',
              '${AppConstants.pointsPerCorrectAnswer} puan',
              AppColors.success,
            ),
            const SizedBox(height: 8),
            _buildPointItem(
              context,
              Icons.style,
              'Flashcard Çalışma',
              '${AppConstants.pointsPerFlashcardReview} puan',
              AppColors.secondary,
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              'Toplam Puanların',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pomodoro: ${userStats.pomodoroPoints} puan (${userStats.totalPomodoroSessions} seans)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              'Quiz: ${userStats.quizPoints} puan (${userStats.totalCorrectAnswers} doğru)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              'Flashcard: ${userStats.flashcardPoints} puan (${userStats.totalFlashcardsReviewed} kart)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Toplam: ${userStats.totalLevelPoints} puan',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  Widget _buildPointItem(
    BuildContext context,
    IconData icon,
    String label,
    String points,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
        Text(
          points,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  void _showAddExamDialog(BuildContext context, WidgetRef ref) {
    final subjectController = TextEditingController();
    DateTime examDate = DateTime.now().add(const Duration(days: 7));
    int colorIndex = 0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Ders Ekle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: subjectController,
                  decoration: const InputDecoration(
                    labelText: 'Ders Adı',
                    hintText: 'örneğin: Matematik',
                    prefixIcon: Icon(Icons.book),
                  ),
                  textCapitalization: TextCapitalization.words,
                  autofocus: true,
                ),
                const SizedBox(height: AppConstants.paddingL),
                Text(
                  'Sınav Tarihi',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppConstants.paddingS),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: examDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => examDate = date);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(AppConstants.paddingM),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today),
                        const SizedBox(width: AppConstants.paddingM),
                        Text(
                          DateFormat('d MMMM yyyy', 'tr_TR').format(examDate),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.paddingL),
                Text(
                  'Renk',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppConstants.paddingS),
                Wrap(
                  spacing: AppConstants.paddingS,
                  children: List.generate(
                    AppColors.subjectColors.length,
                    (index) => GestureDetector(
                      onTap: () => setState(() => colorIndex = index),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.subjectColors[index],
                          shape: BoxShape.circle,
                          border: colorIndex == index
                              ? Border.all(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  width: 3,
                                )
                              : null,
                        ),
                        child: colorIndex == index
                            ? const Icon(Icons.check, color: Colors.white, size: 20)
                            : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () async {
                if (subjectController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ders adı gerekli')),
                  );
                  return;
                }

                final repository = ref.read(examRepositoryProvider);
                await repository.createExam(
                  subject: subjectController.text.trim(),
                  examDate: examDate,
                  colorIndex: colorIndex,
                );

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ders eklendi'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              child: const Text('Ekle'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _QuickActionCard(
      icon: Icons.timer,
      label: 'Günlük Çalışma',
      color: AppColors.secondary,
      onTap: () => context.goToPomodoro(),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: AppConstants.paddingS),
              Text(
                label,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
