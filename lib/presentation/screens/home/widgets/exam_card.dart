import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/colors.dart';
import '../../../../data/models/exam.dart';
import '../../../../core/routes/app_router.dart';

/// Card showing an exam/course with progress
class ExamCard extends StatelessWidget {
  final Exam exam;

  const ExamCard({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM', 'tr_TR');
    final color = AppColors.getSubjectColor(exam.colorIndex);

    return Card(
      elevation: AppConstants.elevationS,
      child: InkWell(
        onTap: () => context.goToExamDetail(exam.id),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  // Color indicator
                  Container(
                    width: 4,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingM),

                  // Subject name and date
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exam.subject,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.event,
                              size: 14,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              dateFormat.format(exam.examDate),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                  ),
                            ),
                            if (exam.isUrgent) ...[
                              const SizedBox(width: AppConstants.paddingS),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${exam.daysRemaining} gün!',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: AppColors.error,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Days remaining
                  Container(
                    padding: const EdgeInsets.all(AppConstants.paddingS),
                    decoration: BoxDecoration(
                      color: exam.isUrgent
                          ? AppColors.error.withValues(alpha: 0.1)
                          : color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppConstants.radiusS),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${exam.daysRemaining}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: exam.isUrgent ? AppColors.error : color,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          'gun',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: exam.isUrgent ? AppColors.error : color,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.paddingM),

              // Materials row
              Row(
                children: [
                  _buildMaterialChip(
                    context,
                    icon: Icons.picture_as_pdf,
                    count: exam.documentIds.length,
                    label: 'PDF',
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  _buildMaterialChip(
                    context,
                    icon: Icons.quiz,
                    count: exam.quizIds.length,
                    label: 'Quiz',
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  _buildMaterialChip(
                    context,
                    icon: Icons.style,
                    count: exam.flashcardIds.length,
                    label: 'Kart',
                  ),
                  const Spacer(),
                  // Study button
                  FilledButton.tonal(
                    onPressed: () => context.goToExamDetail(exam.id),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingM,
                        vertical: AppConstants.paddingS,
                      ),
                    ),
                    child: const Text('Çalış'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMaterialChip(
    BuildContext context, {
    required IconData icon,
    required int count,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingS,
        vertical: AppConstants.paddingXS,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 4),
          Text(
            '$count $label',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
