import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/colors.dart';
import '../../../data/models/flashcard.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/gamification_provider.dart';

/// Flashcard study screen with swipeable cards
class FlashcardStudyScreen extends ConsumerStatefulWidget {
  final String examId;

  const FlashcardStudyScreen({super.key, required this.examId});

  @override
  ConsumerState<FlashcardStudyScreen> createState() => _FlashcardStudyScreenState();
}

class _FlashcardStudyScreenState extends ConsumerState<FlashcardStudyScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _showAnswer = false;
  int _correctCount = 0;
  int _incorrectCount = 0;
  bool _isFinished = false;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_showAnswer) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() {
      _showAnswer = !_showAnswer;
    });
  }

  void _markCorrect(Flashcard flashcard) async {
    final repository = ref.read(flashcardRepositoryProvider);
    await repository.recordReview(flashcardId: flashcard.id, wasCorrect: true);

    setState(() {
      _correctCount++;
    });
    _nextCard();
  }

  void _markIncorrect(Flashcard flashcard) async {
    final repository = ref.read(flashcardRepositoryProvider);
    await repository.recordReview(flashcardId: flashcard.id, wasCorrect: false);

    setState(() {
      _incorrectCount++;
    });
    _nextCard();
  }

  void _nextCard() {
    final flashcardsAsync = ref.read(flashcardsByExamProvider(widget.examId));
    flashcardsAsync.whenData((flashcards) {
      if (_currentIndex < flashcards.length - 1) {
        setState(() {
          _currentIndex++;
          _showAnswer = false;
          _flipController.reset();
        });
      } else {
        // Finished all cards
        setState(() {
          _isFinished = true;
        });

        // Record in gamification
        ref.read(userStatsProvider.notifier).recordFlashcard();
      }
    });
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _showAnswer = false;
      _correctCount = 0;
      _incorrectCount = 0;
      _isFinished = false;
      _flipController.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final flashcardsAsync = ref.watch(flashcardsByExamProvider(widget.examId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashcard Çalış'),
        actions: [
          if (!_isFinished)
            flashcardsAsync.whenData((flashcards) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
                  child: Text(
                    '${_currentIndex + 1}/${flashcards.length}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              );
            }).value ?? const SizedBox.shrink(),
        ],
      ),
      body: flashcardsAsync.when(
        data: (flashcards) {
          if (flashcards.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.style_outlined,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: AppConstants.paddingM),
                  Text(
                    'Henüz flashcard yok',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppConstants.paddingS),
                  Text(
                    'Ders sayfasından flashcard oluşturabilirsiniz',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          if (_isFinished) {
            return _buildResultScreen(flashcards.length);
          }

          final currentCard = flashcards[_currentIndex];
          return _buildStudyScreen(currentCard, flashcards.length);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Hata: $e')),
      ),
    );
  }

  Widget _buildStudyScreen(Flashcard flashcard, int total) {
    return Column(
      children: [
        // Progress bar
        LinearProgressIndicator(
          value: (_currentIndex + 1) / total,
          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
        ),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.paddingL),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Mastery indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _getMasteryIcon(flashcard.masteryLevel),
                      color: _getMasteryColor(flashcard.masteryLevel),
                      size: 20,
                    ),
                    const SizedBox(width: AppConstants.paddingXS),
                    Text(
                      _getMasteryText(flashcard.masteryLevel),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: _getMasteryColor(flashcard.masteryLevel),
                          ),
                    ),
                  ],
                ),

                const SizedBox(height: AppConstants.paddingM),

                // Flashcard
                Expanded(
                  child: GestureDetector(
                    onTap: _flipCard,
                    child: AnimatedBuilder(
                      animation: _flipAnimation,
                      builder: (context, child) {
                        final angle = _flipAnimation.value * 3.14159;
                        final isFront = angle < 1.57;

                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(angle),
                          child: Card(
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppConstants.radiusL),
                            ),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppConstants.paddingXL),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppConstants.radiusL),
                                gradient: isFront
                                    ? LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppColors.primary,
                                          AppColors.primary.withOpacity(0.8),
                                        ],
                                      )
                                    : LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppColors.secondary,
                                          AppColors.secondary.withOpacity(0.8),
                                        ],
                                      ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    isFront ? 'SORU' : 'CEVAP',
                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                          color: Colors.white.withValues(alpha: 0.7),
                                          letterSpacing: 2,
                                        ),
                                  ),
                                  const SizedBox(height: AppConstants.paddingM),
                                  Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()..rotateY(isFront ? 0 : 3.14159),
                                    child: Text(
                                      isFront ? flashcard.front : flashcard.back,
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  const SizedBox(height: AppConstants.paddingL),
                                  if (isFront)
                                    Text(
                                      'Çevirmek için dokun',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Colors.white.withValues(alpha: 0.6),
                                          ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: AppConstants.paddingL),

                // Answer buttons (only shown after flip)
                if (_showAnswer)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingS),
                          child: FilledButton.icon(
                            onPressed: () => _markIncorrect(flashcard),
                            icon: const Icon(Icons.close),
                            label: const Text('Bilmedim'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.error,
                              padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingM),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingS),
                          child: FilledButton.icon(
                            onPressed: () => _markCorrect(flashcard),
                            icon: const Icon(Icons.check),
                            label: const Text('Bildim'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.success,
                              padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingM),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  const SizedBox(height: 56), // Placeholder for button height
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultScreen(int total) {
    final percentage = total > 0 ? (_correctCount / total * 100).round() : 0;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              percentage >= 70 ? Icons.celebration : Icons.trending_up,
              size: 80,
              color: percentage >= 70 ? AppColors.success : AppColors.warning,
            ),
            const SizedBox(height: AppConstants.paddingL),
            Text(
              'Çalışma Tamamlandı!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppConstants.paddingM),

            // Stats
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingL),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _ResultStatItem(
                      icon: Icons.check_circle,
                      value: '$_correctCount',
                      label: 'Doğru',
                      color: AppColors.success,
                    ),
                    _ResultStatItem(
                      icon: Icons.cancel,
                      value: '$_incorrectCount',
                      label: 'Yanlış',
                      color: AppColors.error,
                    ),
                    _ResultStatItem(
                      icon: Icons.percent,
                      value: '$percentage%',
                      label: 'Başarı',
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppConstants.paddingXL),

            FilledButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.replay),
              label: const Text('Tekrar Çalış'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingXL,
                  vertical: AppConstants.paddingM,
                ),
              ),
            ),

            const SizedBox(height: AppConstants.paddingM),

            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Derse Dön'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getMasteryIcon(double level) {
    if (level >= 0.7) return Icons.star;
    if (level >= 0.3) return Icons.star_half;
    return Icons.star_border;
  }

  Color _getMasteryColor(double level) {
    if (level >= 0.7) return AppColors.success;
    if (level >= 0.3) return AppColors.warning;
    return Colors.grey;
  }

  String _getMasteryText(double level) {
    if (level >= 0.7) return 'Öğrenildi';
    if (level >= 0.3) return 'Tekrar gerekli';
    return 'Yeni kart';
  }
}

class _ResultStatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _ResultStatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: AppConstants.paddingXS),
        Text(
          value,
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
