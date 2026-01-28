import 'package:hive/hive.dart';

part 'flashcard.g.dart';

/// Represents a flashcard with front (question) and back (answer)
@HiveType(typeId: 5)
class Flashcard extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String examId;

  @HiveField(2)
  String? documentId;

  @HiveField(3)
  final String front;

  @HiveField(4)
  final String back;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  int difficulty;

  @HiveField(7)
  int timesReviewed;

  @HiveField(8)
  int timesCorrect;

  @HiveField(9)
  DateTime? lastReviewedAt;

  @HiveField(10)
  DateTime? nextReviewAt;

  Flashcard({
    required this.id,
    required this.examId,
    this.documentId,
    required this.front,
    required this.back,
    DateTime? createdAt,
    this.difficulty = 3,
    this.timesReviewed = 0,
    this.timesCorrect = 0,
    this.lastReviewedAt,
    this.nextReviewAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Check if card needs review
  bool get needsReview {
    if (nextReviewAt == null) return true;
    return DateTime.now().isAfter(nextReviewAt!);
  }

  /// Calculate mastery level (0.0 - 1.0)
  double get masteryLevel {
    if (timesReviewed == 0) return 0.0;
    return timesCorrect / timesReviewed;
  }

  /// Get mastery status string
  String get masteryStatus {
    if (timesReviewed == 0) return 'Yeni';
    final level = masteryLevel;
    if (level >= 0.9) return 'Ustalasmis';
    if (level >= 0.7) return 'Iyi';
    if (level >= 0.5) return 'Ogreniliyor';
    return 'Tekrar Gerekli';
  }

  /// Record a review
  Flashcard recordReview({required bool wasCorrect}) {
    // Simple spaced repetition: increase interval if correct, reset if wrong
    final now = DateTime.now();
    Duration interval;

    if (wasCorrect) {
      // Increase interval based on success rate
      final successRate = (timesCorrect + 1) / (timesReviewed + 1);
      if (successRate >= 0.9) {
        interval = const Duration(days: 7);
      } else if (successRate >= 0.7) {
        interval = const Duration(days: 3);
      } else if (successRate >= 0.5) {
        interval = const Duration(days: 1);
      } else {
        interval = const Duration(hours: 12);
      }
    } else {
      // Reset to short interval
      interval = const Duration(hours: 4);
    }

    return copyWith(
      timesReviewed: timesReviewed + 1,
      timesCorrect: wasCorrect ? timesCorrect + 1 : timesCorrect,
      lastReviewedAt: now,
      nextReviewAt: now.add(interval),
    );
  }

  /// Create a copy with updated fields
  Flashcard copyWith({
    String? id,
    String? examId,
    String? documentId,
    String? front,
    String? back,
    DateTime? createdAt,
    int? difficulty,
    int? timesReviewed,
    int? timesCorrect,
    DateTime? lastReviewedAt,
    DateTime? nextReviewAt,
  }) {
    return Flashcard(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      documentId: documentId ?? this.documentId,
      front: front ?? this.front,
      back: back ?? this.back,
      createdAt: createdAt ?? this.createdAt,
      difficulty: difficulty ?? this.difficulty,
      timesReviewed: timesReviewed ?? this.timesReviewed,
      timesCorrect: timesCorrect ?? this.timesCorrect,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
    );
  }

  /// Create from JSON (AI response parsing)
  factory Flashcard.fromJson(Map<String, dynamic> json, String id, String examId) {
    return Flashcard(
      id: id,
      examId: examId,
      front: json['front'] as String? ?? '',
      back: json['back'] as String? ?? '',
      difficulty: json['difficulty'] as int? ?? 3,
    );
  }

  @override
  String toString() {
    return 'Flashcard(id: $id, mastery: ${(masteryLevel * 100).toStringAsFixed(0)}%)';
  }
}
