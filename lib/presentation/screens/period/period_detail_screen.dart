import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../data/models/study_period.dart';
import '../../../data/models/exam.dart';
import '../../providers/period_provider.dart';
import '../home/widgets/exam_card.dart';

/// Provider for a single period by ID
final periodByIdProvider = Provider.family<StudyPeriod?, String>((ref, id) {
  final box = ref.watch(periodsBoxProvider);
  return box.get(id);
});

/// Screen showing period details with exams
class PeriodDetailScreen extends ConsumerWidget {
  final String periodId;

  const PeriodDetailScreen({super.key, required this.periodId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(periodByIdProvider(periodId));
    final examsAsync = ref.watch(examsByPeriodProvider(periodId));

    if (period == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dönem')),
        body: const Center(child: Text('Dönem bulunamadı')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(period.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(context, ref, value, period),
            itemBuilder: (context) => [
              if (!period.isActive)
                const PopupMenuItem(
                  value: 'activate',
                  child: ListTile(
                    leading: Icon(Icons.check_circle),
                    title: Text('Aktif Yap'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              if (!period.isArchived)
                const PopupMenuItem(
                  value: 'archive',
                  child: ListTile(
                    leading: Icon(Icons.archive),
                    title: Text('Arşivle'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete, color: AppColors.error),
                  title: Text('Sil', style: TextStyle(color: AppColors.error)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        children: [
          // Period info card
          _PeriodInfoCard(period: period),

          const SizedBox(height: AppConstants.paddingL),

          // Exams section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Dersler',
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

          examsAsync.when(
            data: (exams) {
              if (exams.isEmpty) {
                return _buildEmptyExams(context);
              }
              return Column(
                children: exams
                    .map((exam) => Padding(
                          padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
                          child: ExamCard(exam: exam),
                        ))
                    .toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Text('Hata: $e'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyExams(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.book_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              'Henüz ders eklemediniz',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              'Sınavlarinizi ekleyerek baslayabilirsiniz',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _handleMenuAction(
    BuildContext context,
    WidgetRef ref,
    String action,
    StudyPeriod period,
  ) async {
    final repository = ref.read(periodRepositoryProvider);

    switch (action) {
      case 'activate':
        await repository.setActivePeriod(period.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Dönem aktif yapildi')),
          );
        }
        break;

      case 'archive':
        await repository.archivePeriod(period.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Dönem arşivlendi')),
          );
          context.pop();
        }
        break;

      case 'delete':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Dönemi Sil'),
            content: const Text(
              'Bu dönem ve içindeki tum dersler silinecek. Bu işlem geri alınamaz.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('İptal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(backgroundColor: AppColors.error),
                child: const Text('Sil'),
              ),
            ],
          ),
        );

        if (confirm == true && context.mounted) {
          await repository.deletePeriod(period.id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Dönem silindi')),
            );
            context.pop();
          }
        }
        break;
    }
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
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: subjectController,
                decoration: const InputDecoration(
                  labelText: 'Ders Adı',
                  hintText: 'örneğin: Matematik',
                ),
                textCapitalization: TextCapitalization.words,
                autofocus: true,
              ),
              const SizedBox(height: AppConstants.paddingM),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Sınav Tarihi'),
                subtitle: Text(DateFormat('d MMMM yyyy').format(examDate)),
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
              ),
              const SizedBox(height: AppConstants.paddingS),
              Wrap(
                spacing: AppConstants.paddingS,
                children: List.generate(
                  AppColors.subjectColors.length,
                  (index) => GestureDetector(
                    onTap: () => setState(() => colorIndex = index),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.subjectColors[index],
                        shape: BoxShape.circle,
                        border: colorIndex == index
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                        boxShadow: colorIndex == index
                            ? [
                                BoxShadow(
                                  color: AppColors.subjectColors[index].withValues(alpha: 0.5),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                )
                              ]
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () async {
                if (subjectController.text.trim().isEmpty) return;

                final repository = ref.read(periodRepositoryProvider);
                await repository.addExam(
                  periodId: periodId,
                  subject: subjectController.text.trim(),
                  examDate: examDate,
                  colorIndex: colorIndex,
                );

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ders eklendi')),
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

class _PeriodInfoCard extends StatelessWidget {
  final StudyPeriod period;

  const _PeriodInfoCard({required this.period});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM yyyy', 'tr_TR');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status badges
            Row(
              children: [
                if (period.isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingS,
                      vertical: AppConstants.paddingXS,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppConstants.radiusS),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Aktif',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                if (period.isArchived) ...[
                  const SizedBox(width: AppConstants.paddingS),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingS,
                      vertical: AppConstants.paddingXS,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppConstants.radiusS),
                    ),
                    child: Text(
                      'Arşivlenmis',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: AppConstants.paddingM),

            // Date range
            Row(
              children: [
                const Icon(Icons.date_range, size: 20),
                const SizedBox(width: AppConstants.paddingS),
                Text(
                  '${dateFormat.format(period.startDate)} - ${dateFormat.format(period.endDate)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),

            const SizedBox(height: AppConstants.paddingM),

            // Progress
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kalan: ${period.daysRemaining} gün',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '${(period.dateProgress * 100).toInt()}%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.paddingXS),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                  child: LinearProgressIndicator(
                    value: period.dateProgress,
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
