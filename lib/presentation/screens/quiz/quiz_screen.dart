import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../data/models/quiz.dart';
import '../../../data/models/question.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/gamification_provider.dart';

/// Quiz taking screen
class QuizScreen extends ConsumerStatefulWidget {
  final String quizId;

  const QuizScreen({super.key, required this.quizId});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _currentQuestionIndex = 0;
  int? _selectedAnswer;
  bool _showResult = false;
  List<int?> _userAnswers = [];
  int _correctAnswers = 0;
  DateTime? _startTime;
  final Stopwatch _stopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _stopwatch.start();
  }

  @override
  void dispose() {
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quiz = ref.watch(quizByIdProvider(widget.quizId));

    if (quiz == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(child: Text('Quiz bulunamadı')),
      );
    }

    // Initialize user answers list
    if (_userAnswers.isEmpty) {
      _userAnswers = List.filled(quiz.questionCount, null);
    }

    final currentQuestion = quiz.questions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / quiz.questionCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(quiz.title),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
              child: Text(
                '${_currentQuestionIndex + 1}/${quiz.questionCount}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.primary.withValues(alpha: 0.2),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.paddingL),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Soru ${_currentQuestionIndex + 1}',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: AppColors.primary,
                                ),
                          ),
                          const SizedBox(height: AppConstants.paddingS),
                          Text(
                            currentQuestion.questionText,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.paddingL),

                  // Answer options
                  ...List.generate(
                    currentQuestion.options.length,
                    (index) => _buildAnswerOption(
                      context,
                      index,
                      currentQuestion.options[index],
                      currentQuestion,
                    ),
                  ),

                  // Explanation (shown after answering)
                  if (_showResult && currentQuestion.explanation != null) ...[
                    const SizedBox(height: AppConstants.paddingL),
                    Card(
                      color: AppColors.info.withValues(alpha: 0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(AppConstants.paddingM),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline, color: AppColors.info),
                            const SizedBox(width: AppConstants.paddingS),
                            Expanded(
                              child: Text(
                                currentQuestion.explanation!,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Bottom navigation
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              child: Row(
                children: [
                  // Previous button
                  if (_currentQuestionIndex > 0)
                    OutlinedButton(
                      onPressed: _goToPrevious,
                      child: const Text('Onceki'),
                    )
                  else
                    const SizedBox.shrink(),

                  const Spacer(),

                  // Next/Finish button
                  if (_showResult)
                    FilledButton(
                      onPressed: _currentQuestionIndex < quiz.questionCount - 1
                          ? _goToNext
                          : () => _finishQuiz(quiz),
                      child: Text(
                        _currentQuestionIndex < quiz.questionCount - 1
                            ? 'Sonraki'
                            : 'Bitir',
                      ),
                    )
                  else
                    FilledButton(
                      onPressed: _selectedAnswer != null ? _checkAnswer : null,
                      child: const Text('Kontrol Et'),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerOption(
    BuildContext context,
    int index,
    String option,
    Question question,
  ) {
    final isSelected = _selectedAnswer == index;
    final isCorrect = question.correctAnswer == index;

    Color? backgroundColor;
    Color? borderColor;
    Color? textColor;

    if (_showResult) {
      if (isCorrect) {
        backgroundColor = AppColors.success.withValues(alpha: 0.1);
        borderColor = AppColors.success;
        textColor = AppColors.success;
      } else if (isSelected && !isCorrect) {
        backgroundColor = AppColors.error.withValues(alpha: 0.1);
        borderColor = AppColors.error;
        textColor = AppColors.error;
      }
    } else if (isSelected) {
      backgroundColor = AppColors.primary.withValues(alpha: 0.1);
      borderColor = AppColors.primary;
      textColor = AppColors.primary;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
      child: InkWell(
        onTap: _showResult ? null : () => _selectAnswer(index),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border.all(
              color: borderColor ?? Theme.of(context).colorScheme.outline,
              width: isSelected || (_showResult && isCorrect) ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected || (_showResult && isCorrect)
                      ? (textColor ?? AppColors.primary)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: textColor ?? Theme.of(context).colorScheme.outline,
                  ),
                ),
                child: Center(
                  child: Text(
                    String.fromCharCode(65 + index), // A, B, C, D
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSelected || (_showResult && isCorrect)
                          ? Colors.white
                          : (textColor ?? Theme.of(context).colorScheme.onSurface),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppConstants.paddingM),
              Expanded(
                child: Text(
                  option,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: textColor,
                        fontWeight: isSelected || (_showResult && isCorrect)
                            ? FontWeight.w600
                            : null,
                      ),
                ),
              ),
              if (_showResult && isCorrect)
                const Icon(Icons.check_circle, color: AppColors.success),
              if (_showResult && isSelected && !isCorrect)
                const Icon(Icons.cancel, color: AppColors.error),
            ],
          ),
        ),
      ),
    );
  }

  void _selectAnswer(int index) {
    setState(() {
      _selectedAnswer = index;
    });
  }

  void _checkAnswer() {
    final quiz = ref.read(quizByIdProvider(widget.quizId));
    if (quiz == null) return;

    final currentQuestion = quiz.questions[_currentQuestionIndex];
    final isCorrect = _selectedAnswer == currentQuestion.correctAnswer;

    setState(() {
      _showResult = true;
      _userAnswers[_currentQuestionIndex] = _selectedAnswer;
      if (isCorrect) {
        _correctAnswers++;
      }
    });
  }

  void _goToNext() {
    final quiz = ref.read(quizByIdProvider(widget.quizId));
    if (quiz == null) return;

    if (_currentQuestionIndex < quiz.questionCount - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedAnswer = _userAnswers[_currentQuestionIndex];
        _showResult = _selectedAnswer != null;
      });
    }
  }

  void _goToPrevious() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
        _selectedAnswer = _userAnswers[_currentQuestionIndex];
        _showResult = _selectedAnswer != null;
      });
    }
  }

  Future<void> _finishQuiz(Quiz quiz) async {
    _stopwatch.stop();
    final timeSeconds = _stopwatch.elapsed.inSeconds;

    // Record the attempt
    final quizRepository = ref.read(quizRepositoryProvider);
    await quizRepository.recordAttempt(
      quizId: widget.quizId,
      score: _correctAnswers,
      timeSeconds: timeSeconds,
    );

    // Record in gamification system
    ref.read(userStatsProvider.notifier).recordQuiz(
      correctAnswers: _correctAnswers,
      totalQuestions: quiz.questionCount,
    );

    if (mounted) {
      // Navigate to result screen
      context.goToQuizResult(
        widget.quizId,
        _correctAnswers,
        quiz.questionCount,
        timeSeconds,
      );
    }
  }
}
