import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/flashcard.dart';
import '../../data/services/ai_service.dart';
import 'ai_provider.dart';

const _uuid = Uuid();

/// Provider for the flashcards Hive box
final flashcardsBoxProvider = Provider<Box<Flashcard>>((ref) {
  return Hive.box<Flashcard>(AppConstants.flashcardsBox);
});

/// Provider for all flashcards
final allFlashcardsProvider = StreamProvider<List<Flashcard>>((ref) async* {
  final box = ref.watch(flashcardsBoxProvider);

  yield box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  await for (final _ in box.watch()) {
    yield box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
});

/// Provider for flashcards by exam ID
final flashcardsByExamProvider = StreamProvider.family<List<Flashcard>, String>((ref, examId) async* {
  final box = ref.watch(flashcardsBoxProvider);

  yield box.values.where((f) => f.examId == examId).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  await for (final _ in box.watch()) {
    yield box.values.where((f) => f.examId == examId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
});

/// Provider for flashcards that need review
final flashcardsNeedingReviewProvider = Provider.family<List<Flashcard>, String>((ref, examId) {
  final flashcardsAsync = ref.watch(flashcardsByExamProvider(examId));
  return flashcardsAsync.when(
    data: (flashcards) => flashcards.where((f) => f.needsReview).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Flashcard repository
class FlashcardRepository {
  final Box<Flashcard> _flashcardsBox;
  final AIService _aiService;

  FlashcardRepository(this._flashcardsBox, this._aiService);

  /// Generate flashcards from content using AI
  Future<List<Flashcard>> generateFlashcards({
    required String examId,
    required String content,
    String? documentId,
    int cardCount = 5,
    String? subjectName,
  }) async {
    final aiCards = await _aiService.generateFlashcards(
      content: content,
      cardCount: cardCount,
      subjectName: subjectName,
    );

    final flashcards = <Flashcard>[];
    for (var i = 0; i < aiCards.length; i++) {
      final card = aiCards[i];
      final flashcard = Flashcard(
        id: _uuid.v4(),
        examId: examId,
        documentId: documentId,
        front: card['front']!,
        back: card['back']!,
      );
      await _flashcardsBox.put(flashcard.id, flashcard);
      flashcards.add(flashcard);
    }

    return flashcards;
  }

  /// Create a manual flashcard
  Future<Flashcard> createFlashcard({
    required String examId,
    required String front,
    required String back,
    String? documentId,
  }) async {
    final flashcard = Flashcard(
      id: _uuid.v4(),
      examId: examId,
      documentId: documentId,
      front: front,
      back: back,
    );

    await _flashcardsBox.put(flashcard.id, flashcard);
    return flashcard;
  }

  /// Record a review
  Future<Flashcard> recordReview({
    required String flashcardId,
    required bool wasCorrect,
  }) async {
    final flashcard = _flashcardsBox.get(flashcardId);
    if (flashcard == null) {
      throw Exception('Flashcard bulunamadi');
    }

    final updated = flashcard.recordReview(wasCorrect: wasCorrect);
    await _flashcardsBox.put(flashcardId, updated);
    return updated;
  }

  /// Delete a flashcard
  Future<void> deleteFlashcard(String flashcardId) async {
    await _flashcardsBox.delete(flashcardId);
  }

  /// Get flashcard by ID
  Flashcard? getFlashcard(String flashcardId) {
    return _flashcardsBox.get(flashcardId);
  }
}

/// Provider for flashcard repository
final flashcardRepositoryProvider = Provider<FlashcardRepository>((ref) {
  final flashcardsBox = ref.watch(flashcardsBoxProvider);
  final aiService = ref.watch(aiServiceProvider);
  return FlashcardRepository(flashcardsBox, aiService);
});
