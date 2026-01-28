import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/colors.dart';
import '../../../core/routes/app_router.dart';

/// Quiz result screen showing score and stats
class QuizResultScreen extends ConsumerWidget {
  final String quizId;
  final int score;
  final int totalQuestions;
  final int timeSeconds;

  const QuizResultScreen({
    super.key,
    required this.quizId,
    required this.score,
    required this.totalQuestions,
    required this.timeSeconds,
  });

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percentage = totalQuestions > 0 ? (score / totalQuestions * 100) : 0.0;
    final isPassing = percentage >= 60;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Sonucu'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Result icon
              Container(
                padding: const EdgeInsets.all(AppConstants.paddingL),
                decoration: BoxDecoration(
                  color: isPassing
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPassing ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                  size: 80,
                  color: isPassing ? AppColors.success : AppColors.error,
                ),
              ),

              const SizedBox(height: AppConstants.paddingL),

              // Congratulations/Encouragement message
              Text(
                isPassing ? 'Tebrikler!' : 'Tekrar Dene!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),

              const SizedBox(height: AppConstants.paddingM),

              // Score
              Text(
                '${percentage.toInt()}%',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isPassing ? AppColors.success : AppColors.error,
                    ),
              ),

              const SizedBox(height: AppConstants.paddingS),

              Text(
                '$score / $totalQuestions dogru',
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: AppConstants.paddingL),

              // Stats card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.paddingM),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatColumn(
                        icon: Icons.timer,
                        value: _formatTime(timeSeconds),
                        label: 'Sure',
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      ),
                      _StatColumn(
                        icon: Icons.check_circle,
                        value: '$score',
                        label: 'Dogru',
                        color: AppColors.success,
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      ),
                      _StatColumn(
                        icon: Icons.cancel,
                        value: '${totalQuestions - score}',
                        label: 'Yanlis',
                        color: AppColors.error,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppConstants.paddingXL),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.goToHome(),
                    icon: const Icon(Icons.home),
                    label: const Text('Ana Sayfa'),
                  ),
                  const SizedBox(width: AppConstants.paddingM),
                  FilledButton.icon(
                    onPressed: () {
                      // Go back to quiz to retry
                      Navigator.pop(context); // Pop result screen
                      Navigator.pop(context); // Pop quiz screen
                      context.goToQuiz(quizId); // Start fresh
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tekrar Dene'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color? color;

  const _StatColumn({
    required this.icon,
    required this.value,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color ?? Theme.of(context).colorScheme.primary),
        const SizedBox(height: AppConstants.paddingXS),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
