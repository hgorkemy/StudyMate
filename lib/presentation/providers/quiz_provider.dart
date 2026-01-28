import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/quiz.dart';
import '../../data/models/question.dart';
import '../../data/services/ai_service.dart';
import 'ai_provider.dart';
import 'exam_provider.dart';

const _uuid = Uuid();

/// Provider for the quizzes Hive box
final quizzesBoxProvider = Provider<Box<Quiz>>((ref) {
  return Hive.box<Quiz>(AppConstants.quizzesBox);
});

/// Provider for all quizzes
final allQuizzesProvider = StreamProvider<List<Quiz>>((ref) async* {
  final box = ref.watch(quizzesBoxProvider);

  // Initial load
  yield box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  // Listen for changes
  await for (final _ in box.watch()) {
    yield box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
});

/// Provider for quizzes by exam ID
final quizzesByExamProvider = StreamProvider.family<List<Quiz>, String>((ref, examId) async* {
  final box = ref.watch(quizzesBoxProvider);

  // Initial load
  yield box.values.where((q) => q.examId == examId).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  // Listen for changes
  await for (final _ in box.watch()) {
    yield box.values.where((q) => q.examId == examId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
});

/// Provider for a single quiz by ID
final quizByIdProvider = Provider.family<Quiz?, String>((ref, quizId) {
  final box = ref.watch(quizzesBoxProvider);
  return box.get(quizId);
});

/// Quiz repository for CRUD operations
class QuizRepository {
  final Box<Quiz> _quizzesBox;
  final AIService _aiService;
  final ExamRepository _examRepository;

  QuizRepository(this._quizzesBox, this._aiService, this._examRepository);

  /// Generate a quiz from text content using AI
  Future<Quiz> generateQuiz({
    required String examId,
    required String content,
    required String title,
    String? documentId,
    int questionCount = 5,
    String? subjectName,
  }) async {
    // Generate questions using AI
    final questions = await _aiService.generateQuiz(
      content: content,
      questionCount: questionCount,
      subjectName: subjectName,
    );

    // Create quiz
    final quiz = Quiz(
      id: _uuid.v4(),
      examId: examId,
      documentId: documentId,
      title: title,
      questions: questions,
    );

    await _quizzesBox.put(quiz.id, quiz);

    // Add quiz to exam
    await _examRepository.addQuizToExam(examId, quiz.id);

    return quiz;
  }

  /// Create a manual quiz
  Future<Quiz> createQuiz({
    required String examId,
    required String title,
    required List<Question> questions,
    String? documentId,
  }) async {
    final quiz = Quiz(
      id: _uuid.v4(),
      examId: examId,
      documentId: documentId,
      title: title,
      questions: questions,
    );

    await _quizzesBox.put(quiz.id, quiz);
    await _examRepository.addQuizToExam(examId, quiz.id);

    return quiz;
  }

  /// Record quiz attempt
  Future<Quiz> recordAttempt({
    required String quizId,
    required int score,
    required int timeSeconds,
  }) async {
    final quiz = _quizzesBox.get(quizId);
    if (quiz == null) {
      throw Exception('Quiz bulunamadi');
    }

    final updatedQuiz = quiz.recordAttempt(
      score: score,
      timeSeconds: timeSeconds,
    );

    await _quizzesBox.put(quizId, updatedQuiz);
    return updatedQuiz;
  }

  /// Delete a quiz
  Future<void> deleteQuiz(String quizId) async {
    final quiz = _quizzesBox.get(quizId);
    if (quiz != null) {
      await _quizzesBox.delete(quizId);
    }
  }

  /// Get quiz by ID
  Quiz? getQuiz(String quizId) {
    return _quizzesBox.get(quizId);
  }
}

/// Provider for quiz repository
final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  final quizzesBox = ref.watch(quizzesBoxProvider);
  final aiService = ref.watch(aiServiceProvider);
  final examRepository = ref.watch(examRepositoryProvider);
  return QuizRepository(quizzesBox, aiService, examRepository);
});

/// State for quiz generation
class QuizGenerationState {
  final bool isLoading;
  final String? error;
  final Quiz? generatedQuiz;

  const QuizGenerationState({
    this.isLoading = false,
    this.error,
    this.generatedQuiz,
  });

  QuizGenerationState copyWith({
    bool? isLoading,
    String? error,
    Quiz? generatedQuiz,
  }) {
    return QuizGenerationState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      generatedQuiz: generatedQuiz ?? this.generatedQuiz,
    );
  }
}

/// Provider for quiz generation state
final quizGenerationProvider = StateNotifierProvider<QuizGenerationNotifier, QuizGenerationState>((ref) {
  return QuizGenerationNotifier(ref);
});

class QuizGenerationNotifier extends StateNotifier<QuizGenerationState> {
  final Ref _ref;

  QuizGenerationNotifier(this._ref) : super(const QuizGenerationState());

  Future<void> generateQuiz({
    required String examId,
    required String content,
    required String title,
    String? documentId,
    int questionCount = 5,
    String? subjectName,
  }) async {
    state = const QuizGenerationState(isLoading: true);

    try {
      final repository = _ref.read(quizRepositoryProvider);
      final quiz = await repository.generateQuiz(
        examId: examId,
        content: content,
        title: title,
        documentId: documentId,
        questionCount: questionCount,
        subjectName: subjectName,
      );
      state = QuizGenerationState(generatedQuiz: quiz);
    } catch (e) {
      state = QuizGenerationState(error: e.toString());
    }
  }

  void reset() {
    state = const QuizGenerationState();
  }
}
