import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../data/models/exam.dart';
import '../../../data/models/document.dart';
import '../../../data/models/quiz.dart';
import '../../../data/models/flashcard.dart';
import '../../../data/services/pdf_service.dart';
import '../../providers/exam_provider.dart';
import '../../providers/document_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/ai_provider.dart';
import '../../providers/flashcard_provider.dart';

/// Screen showing exam details with PDFs, quizzes, and flashcards
class ExamDetailScreen extends ConsumerStatefulWidget {
  final String examId;

  const ExamDetailScreen({super.key, required this.examId});

  @override
  ConsumerState<ExamDetailScreen> createState() => _ExamDetailScreenState();
}

class _ExamDetailScreenState extends ConsumerState<ExamDetailScreen> {
  bool _isUploading = false;
  bool _isProcessing = false;
  bool _isGeneratingFlashcards = false;
  bool _isGeneratingSummary = false;
  bool _isGeneratingQuiz = false;

  @override
  Widget build(BuildContext context) {
    final exam = ref.watch(examByIdProvider(widget.examId));
    final documentsAsync = ref.watch(documentsByExamProvider(widget.examId));
    final quizzesAsync = ref.watch(quizzesByExamProvider(widget.examId));
    final flashcardsAsync = ref.watch(flashcardsByExamProvider(widget.examId));

    if (exam == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ders')),
        body: const Center(child: Text('Ders bulunamadı')),
      );
    }

    final dateFormat = DateFormat('d MMMM yyyy', 'tr_TR');
    final color = AppColors.getSubjectColor(exam.colorIndex);

    return Scaffold(
      appBar: AppBar(
        title: Text(exam.subject),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, exam),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        children: [
          // Exam info card
          _buildExamInfoCard(context, exam, dateFormat, color),

          const SizedBox(height: AppConstants.paddingL),

          // PDF section
          Text(
            'PDF Dosyaları',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),
          _buildPDFSection(documentsAsync),

          const SizedBox(height: AppConstants.paddingL),

          // Quiz section
          Text(
            'Quizler',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),
          _buildQuizSection(quizzesAsync, exam, documentsAsync),

          const SizedBox(height: AppConstants.paddingL),

          // Flashcard section
          Text(
            'Flashcardlar',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),
          _buildFlashcardSection(flashcardsAsync, documentsAsync),

          const SizedBox(height: AppConstants.paddingL),

          // Summary section
          Text(
            'Özet & Anahtar Kelimeler',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),
          _buildSummarySection(documentsAsync),

          const SizedBox(height: AppConstants.paddingL),

          // Exam-specific statistics
          Text(
            'Ders İstatistikleri',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),
          _buildExamStatsCard(context, quizzesAsync, flashcardsAsync),
        ],
      ),
    );
  }

  Widget _buildExamInfoCard(BuildContext context, Exam exam, DateFormat dateFormat, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sınav Tarihi',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        dateFormat.format(exam.examDate),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '${exam.daysRemaining}',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: exam.isUrgent ? AppColors.error : color,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      'gün kaldı',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPDFSection(AsyncValue<List<Document>> documentsAsync) {
    return Column(
      children: [
        // Upload button
        Card(
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(AppConstants.paddingS),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: _isUploading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_file, color: AppColors.error),
            ),
            title: const Text('PDF Yükle'),
            subtitle: const Text('PDF dosyasi seç'),
            trailing: const Icon(Icons.add_circle_outline),
            onTap: _isUploading ? null : _uploadPDF,
          ),
        ),

        // Documents list
        documentsAsync.when(
          data: (documents) {
            if (documents.isEmpty) {
              return const SizedBox.shrink();
            }
            return Column(
              children: documents.map((doc) => _buildDocumentCard(doc)).toList(),
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (e, s) => Text('Hata: $e'),
        ),
      ],
    );
  }

  Widget _buildDocumentCard(Document doc) {
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(AppConstants.paddingS),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
          ),
          child: const Icon(Icons.picture_as_pdf, color: AppColors.error),
        ),
        title: Text(
          doc.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          doc.isProcessed
              ? (doc.hasError ? 'Hata: ${doc.processingError}' : '${doc.wordCount} kelime')
              : 'İşleniyor...',
          style: TextStyle(
            color: doc.hasError ? AppColors.error : null,
          ),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            switch (value) {
              case 'process':
                await _processDocument(doc);
                break;
              case 'quiz':
                await _generateQuizFromDocument(doc);
                break;
              case 'flashcard':
                await _generateFlashcardsFromDocument(doc);
                break;
              case 'summary':
                await _generateSummaryFromDocument(doc);
                break;
              case 'delete':
                await _deleteDocument(doc);
                break;
            }
          },
          itemBuilder: (context) => [
            if (!doc.isProcessed)
              const PopupMenuItem(
                value: 'process',
                child: ListTile(
                  leading: Icon(Icons.refresh),
                  title: Text('İşlemini Başlat'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            if (doc.hasText)
              const PopupMenuItem(
                value: 'quiz',
                child: ListTile(
                  leading: Icon(Icons.quiz),
                  title: Text('Quiz Oluştur'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            if (doc.hasText)
              const PopupMenuItem(
                value: 'flashcard',
                child: ListTile(
                  leading: Icon(Icons.style),
                  title: Text('Flashcard Oluştur'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            if (doc.hasText)
              const PopupMenuItem(
                value: 'summary',
                child: ListTile(
                  leading: Icon(Icons.summarize),
                  title: Text('Özet Oluştur'),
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
      ),
    );
  }

  Widget _buildQuizSection(AsyncValue<List<Quiz>> quizzesAsync, Exam exam, AsyncValue<List<Document>> documentsAsync) {
    final hasApiKey = ref.watch(hasApiKeyProvider);
    final remainingRequests = ref.watch(remainingAIRequestsProvider);

    return Column(
      children: [
        // Create quiz button
        Card(
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(AppConstants.paddingS),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: _isGeneratingQuiz
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.quiz, color: AppColors.primary),
            ),
            title: const Text('Quiz Oluştur'),
            subtitle: const Text('AI ile PDF\'den quiz oluştur'),
            trailing: const Icon(Icons.add_circle_outline),
            onTap: _isGeneratingQuiz ? null : () => _showSelectDocumentForQuiz(documentsAsync),
          ),
        ),

        // Info about AI usage - API key required
        if (!hasApiKey)
          Padding(
            padding: const EdgeInsets.only(top: AppConstants.paddingS),
            child: Card(
              color: AppColors.info.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: AppColors.info),
                        const SizedBox(width: AppConstants.paddingS),
                        Text(
                          'AI Ozellikleri',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.paddingS),
                    Text(
                      'Quiz, flashcard ve özet oluşturma gibi AI ozelliklerini kullanmak için Gemini API anahtarı gereklidir.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppConstants.paddingM),
                    Text(
                      'API anahtarı nasil alinir?',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppConstants.paddingXS),
                    Text(
                      '1. Google AI Studio\'ya gidin (aistudio.google.com)\n'
                      '2. Google hesabinizla giriş yapin\n'
                      '3. "Get API Key" butonuna tıklayın\n'
                      '4. "Create API Key" ile yeni anahtar oluşturun\n'
                      '5. Anahtarı kopyalayıp Ayarlar\'a yapistin',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: AppConstants.paddingM),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => context.goToSettings(),
                        icon: const Icon(Icons.settings, size: 18),
                        label: const Text('Ayarlara Git'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Quizzes list
        quizzesAsync.when(
          data: (quizzes) {
            if (quizzes.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.paddingL),
                  child: Column(
                    children: [
                      Icon(
                        Icons.quiz_outlined,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: AppConstants.paddingS),
                      Text(
                        'Henüz quiz yok',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppConstants.paddingXS),
                      Text(
                        'Yukardaki butonu kullanarak PDF\'den quiz oluşturabilirsiniz',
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
            return Column(
              children: quizzes.map((quiz) => _buildQuizCard(quiz)).toList(),
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (e, s) => Text('Hata: $e'),
        ),
      ],
    );
  }

  Widget _buildQuizCard(Quiz quiz) {
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(AppConstants.paddingS),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
          ),
          child: const Icon(Icons.quiz, color: AppColors.primary),
        ),
        title: Text(quiz.title),
        subtitle: Text(
          quiz.hasBeenAttempted
              ? 'Son skor: ${quiz.lastScorePercentage.toInt()}% (${quiz.attemptCount} deneme)'
              : '${quiz.questionCount} soru',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () => _confirmDeleteQuiz(quiz),
              tooltip: 'Quizi Sil',
            ),
            FilledButton.tonal(
              onPressed: () => context.goToQuiz(quiz.id),
              child: Text(quiz.hasBeenAttempted ? 'Tekrarla' : 'Coz'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteQuiz(Quiz quiz) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quizi Sil'),
        content: Text('${quiz.title} quizini silmek istediğinize emin misiniz?'),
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

    if (confirm == true) {
      final quizRepository = ref.read(quizRepositoryProvider);
      await quizRepository.deleteQuiz(quiz.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quiz silindi')),
        );
      }
    }
  }

  Future<void> _confirmDeleteAllFlashcards(List<Flashcard> flashcards) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tum Flashcardları Sil'),
        content: Text('${flashcards.length} flashcard silinecek. Bu işlem geri alınamaz!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Tümü Sil'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final flashcardRepository = ref.read(flashcardRepositoryProvider);
      for (final flashcard in flashcards) {
        await flashcardRepository.deleteFlashcard(flashcard.id);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${flashcards.length} flashcard silindi')),
        );
      }
    }
  }

  Widget _buildFlashcardSection(
    AsyncValue<List<Flashcard>> flashcardsAsync,
    AsyncValue<List<Document>> documentsAsync,
  ) {
    return Column(
      children: [
        // Create flashcard button
        Card(
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(AppConstants.paddingS),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: _isGeneratingFlashcards
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.style, color: AppColors.secondary),
            ),
            title: const Text('Flashcard Oluştur'),
            subtitle: const Text('AI ile kart oluştur veya manuel ekle'),
            trailing: const Icon(Icons.add_circle_outline),
            onTap: _isGeneratingFlashcards ? null : () => _showCreateFlashcardDialog(documentsAsync),
          ),
        ),

        // Flashcards list
        flashcardsAsync.when(
          data: (flashcards) {
            if (flashcards.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.paddingL),
                  child: Column(
                    children: [
                      Icon(
                        Icons.style_outlined,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: AppConstants.paddingS),
                      Text(
                        'Henüz flashcard yok',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppConstants.paddingXS),
                      Text(
                        'PDF\'lerden AI ile flashcard oluşturabilir veya manuel ekleyebilirsiniz',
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

            final needsReview = flashcards.where((f) => f.needsReview).toList();

            return Column(
              children: [
                // Study button
                if (flashcards.isNotEmpty)
                  Card(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    child: ListTile(
                      leading: const Icon(Icons.play_circle_fill, color: AppColors.secondary, size: 32),
                      title: Text(
                        'Flashcard Çalış (${flashcards.length} kart)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: needsReview.isNotEmpty
                          ? Text('${needsReview.length} kart tekrar gerektiriyor')
                          : const Text('Tum kartlari gozden gecir'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => context.goToFlashcardStudy(widget.examId),
                    ),
                  ),

                const SizedBox(height: AppConstants.paddingS),

                // Flashcard summary
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.paddingM),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _FlashcardStatItem(
                          count: flashcards.length,
                          label: 'Toplam',
                          color: AppColors.primary,
                        ),
                        _FlashcardStatItem(
                          count: flashcards.where((f) => f.masteryLevel >= 0.7).length,
                          label: 'Öğrenildi',
                          color: AppColors.success,
                        ),
                        _FlashcardStatItem(
                          count: needsReview.length,
                          label: 'Tekrar',
                          color: AppColors.warning,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppConstants.paddingS),

                // Delete all flashcards button
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.delete_outline, color: AppColors.error),
                    title: const Text('Tum Flashcardları Sil'),
                    subtitle: Text('${flashcards.length} kart silinecek'),
                    onTap: () => _confirmDeleteAllFlashcards(flashcards),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (e, s) => Text('Hata: $e'),
        ),
      ],
    );
  }

  Widget _buildSummarySection(AsyncValue<List<Document>> documentsAsync) {
    return documentsAsync.when(
      data: (documents) {
        final documentsWithSummary = documents.where((d) => d.aiSummary != null && d.aiSummary!.isNotEmpty).toList();
        final documentsWithText = documents.where((d) => d.hasText).toList();

        if (documentsWithText.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingL),
              child: Column(
                children: [
                  Icon(
                    Icons.summarize_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: AppConstants.paddingS),
                  Text(
                    'Henüz özet yok',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppConstants.paddingXS),
                  Text(
                    'PDF yükleyip AI ile özet ve anahtar kelimeler oluşturabilirsiniz',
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

        if (documentsWithSummary.isEmpty) {
          return Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(AppConstants.paddingS),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
                child: _isGeneratingSummary
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.summarize, color: AppColors.info),
              ),
              title: const Text('Özet Oluştur'),
              subtitle: Text('${documentsWithText.length} PDF için özet oluşturun'),
              trailing: const Icon(Icons.auto_awesome),
              onTap: _isGeneratingSummary ? null : () => _showSelectDocumentForSummary(documentsWithText),
            ),
          );
        }

        return Column(
          children: [
            // Generate more summaries button
            if (documentsWithText.length > documentsWithSummary.length)
              Card(
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(AppConstants.paddingS),
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppConstants.radiusS),
                    ),
                    child: _isGeneratingSummary
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add, color: AppColors.info),
                  ),
                  title: const Text('Diğer PDF\'ler için Özet Oluştur'),
                  subtitle: Text('${documentsWithText.length - documentsWithSummary.length} PDF özetlenmedi'),
                  onTap: _isGeneratingSummary
                      ? null
                      : () => _showSelectDocumentForSummary(
                            documentsWithText.where((d) => d.aiSummary == null || d.aiSummary!.isEmpty).toList(),
                          ),
                ),
              ),

            // Summaries list
            ...documentsWithSummary.map((doc) => _buildSummaryCard(doc)),
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (e, s) => Text('Hata: $e'),
    );
  }

  Widget _buildSummaryCard(Document doc) {
    return Card(
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(AppConstants.paddingS),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
          ),
          child: const Icon(Icons.summarize, color: AppColors.info),
        ),
        title: Text(
          doc.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: doc.keywords != null && doc.keywords!.isNotEmpty
            ? Wrap(
                spacing: 4,
                children: doc.keywords!.take(3).map((k) => Chip(
                  label: Text(k, style: const TextStyle(fontSize: 10)),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                )).toList(),
              )
            : null,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (doc.aiSummary != null && doc.aiSummary!.isNotEmpty) ...[
                  Text(
                    'Özet',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppConstants.paddingS),
                  Text(
                    doc.aiSummary!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                if (doc.keywords != null && doc.keywords!.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.paddingM),
                  Text(
                    'Anahtar Kelimeler',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppConstants.paddingS),
                  Wrap(
                    spacing: AppConstants.paddingS,
                    runSpacing: AppConstants.paddingS,
                    children: doc.keywords!
                        .map((keyword) => Chip(
                              label: Text(keyword),
                              backgroundColor: AppColors.info.withValues(alpha: 0.1),
                            ))
                        .toList(),
                  ),
                ],
                const SizedBox(height: AppConstants.paddingM),
                OutlinedButton.icon(
                  onPressed: () => _confirmDeleteSummary(doc),
                  icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 18),
                  label: const Text('Özeti Sil', style: TextStyle(color: AppColors.error)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteSummary(Document doc) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Özeti Sil'),
        content: Text('${doc.fileName} için oluşturulan özet silinecek.'),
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

    if (confirm == true) {
      final documentsBox = ref.read(documentsBoxProvider);
      final updatedDoc = doc.copyWith(
        aiSummary: null,
        keywords: null,
      );
      // Need to set these to empty instead of null for Hive
      final docToSave = Document(
        id: doc.id,
        examId: doc.examId,
        fileName: doc.fileName,
        filePath: doc.filePath,
        extractedText: doc.extractedText,
        aiSummary: '',
        keywords: [],
        uploadedAt: doc.uploadedAt,
        isProcessed: doc.isProcessed,
        pageCount: doc.pageCount,
        fileSize: doc.fileSize,
        processingError: doc.processingError,
      );
      await documentsBox.put(doc.id, docToSave);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Özet silindi')),
        );
      }
    }
  }

  Future<void> _uploadPDF() async {
    setState(() => _isUploading = true);

    try {
      final pdfService = ref.read(pdfServiceProvider);
      final file = await pdfService.pickPDFFile();

      if (file == null) {
        setState(() => _isUploading = false);
        return;
      }

      // Copy file to app directory
      final newPath = await pdfService.copyToAppDirectory(file);
      final fileSize = await pdfService.getFileSize(newPath);

      // Create document record
      final documentsBox = ref.read(documentsBoxProvider);
      final examRepository = ref.read(examRepositoryProvider);

      const uuid = Uuid();
      final document = Document(
        id: uuid.v4(),
        examId: widget.examId,
        fileName: file.name,
        filePath: newPath,
        fileSize: fileSize,
        isProcessed: false,
      );

      await documentsBox.put(document.id, document);
      await examRepository.addDocumentToExam(widget.examId, document.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF yüklendi')),
        );
      }

      // Auto-process the document
      await _processDocument(document);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _processDocument(Document doc) async {
    setState(() => _isProcessing = true);

    try {
      final pdfService = ref.read(pdfServiceProvider);
      final documentsBox = ref.read(documentsBoxProvider);

      // Extract text from PDF
      final text = await pdfService.extractText(doc.filePath);
      final pageCount = await pdfService.getPageCount(doc.filePath);

      // Update document with extracted text
      final updatedDoc = doc.copyWith(
        extractedText: text,
        pageCount: pageCount,
        isProcessed: true,
        processingError: null,
      );

      await documentsBox.put(doc.id, updatedDoc);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF işlendi')),
        );
      }
    } catch (e) {
      // Update document with error
      final documentsBox = ref.read(documentsBoxProvider);
      final updatedDoc = doc.copyWith(
        isProcessed: true,
        processingError: e.toString(),
      );
      await documentsBox.put(doc.id, updatedDoc);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF işleme hatasi: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _generateQuizFromDocument(Document doc) async {
    if (!doc.hasText) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF içeriği bulunamadı')),
      );
      return;
    }

    // Show quiz generation dialog
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _QuizGenerationDialog(
        documentName: doc.fileName,
      ),
    );

    if (result == null) return;

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Quiz oluşturuluyor...'),
          ],
        ),
      ),
    );

    try {
      final exam = ref.read(examByIdProvider(widget.examId));
      final quizRepository = ref.read(quizRepositoryProvider);

      await quizRepository.generateQuiz(
        examId: widget.examId,
        content: doc.extractedText!,
        title: result['title'] as String,
        documentId: doc.id,
        questionCount: result['questionCount'] as int,
        subjectName: exam?.subject,
      );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quiz oluşturuldu')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Quiz oluşturma hatasi: $e')),
        );
      }
    }
  }

  Future<void> _deleteDocument(Document doc) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('PDF Sil'),
        content: Text('${doc.fileName} dosyasını silmek istediğinize emin misiniz?'),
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

    if (confirm == true) {
      final documentRepository = ref.read(documentRepositoryProvider);
      await documentRepository.deleteDocument(doc.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF silindi')),
        );
      }
    }
  }

  Future<void> _generateFlashcardsFromDocument(Document doc) async {
    if (!doc.hasText) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF içeriği bulunamadı')),
      );
      return;
    }

    // Show flashcard generation dialog
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _FlashcardGenerationDialog(
        documentName: doc.fileName,
      ),
    );

    if (result == null) return;

    // Show loading
    setState(() => _isGeneratingFlashcards = true);

    try {
      final exam = ref.read(examByIdProvider(widget.examId));
      final flashcardRepository = ref.read(flashcardRepositoryProvider);

      await flashcardRepository.generateFlashcards(
        examId: widget.examId,
        content: doc.extractedText!,
        documentId: doc.id,
        cardCount: result['cardCount'] as int,
        subjectName: exam?.subject,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Flashcardlar oluşturuldu')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Flashcard oluşturma hatasi: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGeneratingFlashcards = false);
      }
    }
  }

  Future<void> _generateSummaryFromDocument(Document doc) async {
    if (!doc.hasText) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF içeriği bulunamadı')),
      );
      return;
    }

    setState(() => _isGeneratingSummary = true);

    try {
      final exam = ref.read(examByIdProvider(widget.examId));
      final aiService = ref.read(aiServiceProvider);
      final documentsBox = ref.read(documentsBoxProvider);

      final result = await aiService.generateSummary(
        content: doc.extractedText!,
        subjectName: exam?.subject,
      );

      final updatedDoc = doc.copyWith(
        aiSummary: result['summary'],
        keywords: List<String>.from(result['keywords'] ?? []),
      );

      await documentsBox.put(doc.id, updatedDoc);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Özet oluşturuldu')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Özet oluşturma hatasi: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGeneratingSummary = false);
      }
    }
  }

  void _showCreateFlashcardDialog(AsyncValue<List<Document>> documentsAsync) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.auto_awesome),
              title: const Text('AI ile Flashcard Oluştur'),
              subtitle: const Text('PDF\'den otomatik kartlar oluştur'),
              onTap: () {
                Navigator.pop(context);
                documentsAsync.whenData((documents) {
                  final docsWithText = documents.where((d) => d.hasText).toList();
                  if (docsWithText.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('İşlenebilir PDF bulunamadı')),
                    );
                    return;
                  }
                  _showSelectDocumentForFlashcards(docsWithText);
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Manuel Flashcard Ekle'),
              subtitle: const Text('Kendi kartını oluştur'),
              onTap: () {
                Navigator.pop(context);
                _showManualFlashcardDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSelectDocumentForFlashcards(List<Document> documents) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('PDF Seç'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final doc = documents[index];
              return ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: AppColors.error),
                title: Text(doc.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${doc.wordCount} kelime'),
                onTap: () {
                  Navigator.pop(context);
                  _generateFlashcardsFromDocument(doc);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
        ],
      ),
    );
  }

  void _showSelectDocumentForQuiz(AsyncValue<List<Document>> documentsAsync) {
    documentsAsync.whenData((documents) {
      final docsWithText = documents.where((d) => d.hasText).toList();
      if (docsWithText.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('İşlenebilir PDF bulunamadı. Önce PDF yükleyin.')),
        );
        return;
      }

      if (docsWithText.length == 1) {
        _generateQuizFromDocument(docsWithText.first);
        return;
      }

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('PDF Seç'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: docsWithText.length,
              itemBuilder: (context, index) {
                final doc = docsWithText[index];
                return ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: AppColors.error),
                  title: Text(doc.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${doc.wordCount} kelime'),
                  onTap: () {
                    Navigator.pop(context);
                    _generateQuizFromDocument(doc);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
          ],
        ),
      );
    });
  }

  void _showSelectDocumentForSummary(List<Document> documents) {
    if (documents.length == 1) {
      _generateSummaryFromDocument(documents.first);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('PDF Seç'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final doc = documents[index];
              return ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: AppColors.error),
                title: Text(doc.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${doc.wordCount} kelime'),
                onTap: () {
                  Navigator.pop(context);
                  _generateSummaryFromDocument(doc);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
        ],
      ),
    );
  }

  void _showManualFlashcardDialog() {
    final frontController = TextEditingController();
    final backController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Flashcard Ekle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: frontController,
              decoration: const InputDecoration(
                labelText: 'Ön Yüz (Soru)',
                hintText: 'Soru veya kavram yazın',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: AppConstants.paddingM),
            TextField(
              controller: backController,
              decoration: const InputDecoration(
                labelText: 'Arka Yüz (Cevap)',
                hintText: 'Cevap veya açıklama yazın',
              ),
              maxLines: 3,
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
              if (frontController.text.trim().isEmpty || backController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('On ve arka yuz gerekli')),
                );
                return;
              }

              final flashcardRepository = ref.read(flashcardRepositoryProvider);
              await flashcardRepository.createFlashcard(
                examId: widget.examId,
                front: frontController.text.trim(),
                back: backController.text.trim(),
              );

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Flashcard eklendi')),
                );
              }
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Exam exam) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dersi Sil'),
        content: Text(
          '${exam.subject} dersini silmek istediğinize emin misiniz?',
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
      final repository = ref.read(examRepositoryProvider);
      await repository.deleteExam(exam.id);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ders silindi')),
        );
      }
    }
  }

  Widget _buildExamStatsCard(
    BuildContext context,
    AsyncValue<List<Quiz>> quizzesAsync,
    AsyncValue<List<Flashcard>> flashcardsAsync,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          children: [
            // Quiz stats
            quizzesAsync.when(
              data: (quizzes) {
                if (quizzes.isEmpty) {
                  return _buildStatRow(
                    context,
                    icon: Icons.quiz,
                    label: 'Quiz',
                    value: 'Henüz quiz yok',
                    color: AppColors.primary,
                  );
                }

                final attemptedQuizzes = quizzes.where((q) => q.hasBeenAttempted).toList();
                final totalAttempts = quizzes.fold<int>(0, (sum, q) => sum + q.attemptCount);

                double avgScore = 0;
                if (attemptedQuizzes.isNotEmpty) {
                  final totalScore = attemptedQuizzes.fold<double>(
                    0, (sum, q) => sum + q.bestScorePercentage);
                  avgScore = totalScore / attemptedQuizzes.length;
                }

                return _buildStatRow(
                  context,
                  icon: Icons.quiz,
                  label: 'Quiz Başarısi',
                  value: attemptedQuizzes.isEmpty
                      ? '${quizzes.length} quiz (çözülmemiş)'
                      : '%${avgScore.toInt()} ortalama (${totalAttempts} deneme)',
                  color: AppColors.primary,
                );
              },
              loading: () => _buildStatRow(
                context,
                icon: Icons.quiz,
                label: 'Quiz',
                value: 'Yükleniyor...',
                color: AppColors.primary,
              ),
              error: (_, __) => _buildStatRow(
                context,
                icon: Icons.quiz,
                label: 'Quiz',
                value: 'Hata',
                color: AppColors.error,
              ),
            ),

            const Divider(height: 24),

            // Flashcard stats
            flashcardsAsync.when(
              data: (flashcards) {
                if (flashcards.isEmpty) {
                  return _buildStatRow(
                    context,
                    icon: Icons.style,
                    label: 'Flashcard',
                    value: 'Henüz flashcard yok',
                    color: AppColors.secondary,
                  );
                }

                final reviewedCards = flashcards.where((f) => f.timesReviewed > 0).toList();
                final masteredCards = flashcards.where((f) => f.masteryLevel >= 0.7).length;

                double avgMastery = 0;
                if (reviewedCards.isNotEmpty) {
                  avgMastery = reviewedCards.fold<double>(
                    0, (sum, f) => sum + f.masteryLevel) / reviewedCards.length;
                }

                return _buildStatRow(
                  context,
                  icon: Icons.style,
                  label: 'Flashcard Hakimiyeti',
                  value: reviewedCards.isEmpty
                      ? '${flashcards.length} kart (çalışmamis)'
                      : '%${(avgMastery * 100).toInt()} hakimiyet ($masteredCards/${flashcards.length} öğrenildi)',
                  color: AppColors.secondary,
                );
              },
              loading: () => _buildStatRow(
                context,
                icon: Icons.style,
                label: 'Flashcard',
                value: 'Yükleniyor...',
                color: AppColors.secondary,
              ),
              error: (_, __) => _buildStatRow(
                context,
                icon: Icons.style,
                label: 'Flashcard',
                value: 'Hata',
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppConstants.paddingS),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: AppConstants.paddingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FlashcardStatItem extends StatelessWidget {
  final int count;
  final String label;
  final Color color;

  const _FlashcardStatItem({
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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

class _FlashcardGenerationDialog extends StatefulWidget {
  final String documentName;

  const _FlashcardGenerationDialog({required this.documentName});

  @override
  State<_FlashcardGenerationDialog> createState() => _FlashcardGenerationDialogState();
}

class _FlashcardGenerationDialogState extends State<_FlashcardGenerationDialog> {
  int _cardCount = 5;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Flashcard Oluştur'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kaynak: ${widget.documentName}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppConstants.paddingL),
          Text(
            'Kart Sayisi',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppConstants.paddingS),
          Row(
            children: [
              IconButton(
                onPressed: _cardCount > 3
                    ? () => setState(() => _cardCount--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(
                '$_cardCount',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              IconButton(
                onPressed: _cardCount < 15
                    ? () => setState(() => _cardCount++)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context, {
              'cardCount': _cardCount,
            });
          },
          child: const Text('Oluştur'),
        ),
      ],
    );
  }
}

class _QuizGenerationDialog extends StatefulWidget {
  final String documentName;

  const _QuizGenerationDialog({required this.documentName});

  @override
  State<_QuizGenerationDialog> createState() => _QuizGenerationDialogState();
}

class _QuizGenerationDialogState extends State<_QuizGenerationDialog> {
  final _titleController = TextEditingController();
  int _questionCount = 5;

  @override
  void initState() {
    super.initState();
    // Set default title based on document name
    final baseName = widget.documentName.replaceAll('.pdf', '');
    _titleController.text = '$baseName Quiz';
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Quiz Oluştur'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Quiz Basligi',
              hintText: 'Quiz adı girin',
            ),
          ),
          const SizedBox(height: AppConstants.paddingL),
          Text(
            'Soru Sayisi',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppConstants.paddingS),
          Row(
            children: [
              IconButton(
                onPressed: _questionCount > 3
                    ? () => setState(() => _questionCount--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(
                '$_questionCount',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              IconButton(
                onPressed: _questionCount < 10
                    ? () => setState(() => _questionCount++)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        FilledButton(
          onPressed: () {
            if (_titleController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Quiz basligi gerekli')),
              );
              return;
            }
            Navigator.pop(context, {
              'title': _titleController.text.trim(),
              'questionCount': _questionCount,
            });
          },
          child: const Text('Oluştur'),
        ),
      ],
    );
  }
}
