import 'package:hive/hive.dart';
import 'question.dart';

part 'quiz.g.dart';

/// Represents a quiz containing multiple questions
@HiveType(typeId: 3)
class Quiz extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String examId;

  @HiveField(2)
  String? documentId;

  @HiveField(3)
  final String title;

  @HiveField(4)
  final List<Question> questions;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  int? lastScore;

  @HiveField(7)
  DateTime? lastAttemptDate;

  @HiveField(8)
  int attemptCount;

  @HiveField(9)
  int? bestScore;

  @HiveField(10)
  int? totalTimeSeconds;

  Quiz({
    required this.id,
    required this.examId,
    this.documentId,
    required this.title,
    required this.questions,
    DateTime? createdAt,
    this.lastScore,
    this.lastAttemptDate,
    this.attemptCount = 0,
    this.bestScore,
    this.totalTimeSeconds,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Number of questions in the quiz
  int get questionCount => questions.length;

  /// Check if quiz has been attempted
  bool get hasBeenAttempted => attemptCount > 0;

  /// Calculate average score percentage
  double get lastScorePercentage {
    if (lastScore == null || questionCount == 0) return 0.0;
    return (lastScore! / questionCount) * 100;
  }

  /// Calculate best score percentage
  double get bestScorePercentage {
    if (bestScore == null || questionCount == 0) return 0.0;
    return (bestScore! / questionCount) * 100;
  }

  /// Get difficulty level based on questions
  double get averageDifficulty {
    if (questions.isEmpty) return 3.0;
    final sum = questions.fold<int>(0, (sum, q) => sum + q.difficulty);
    return sum / questions.length;
  }

  /// Format time taken
  String get formattedTime {
    if (totalTimeSeconds == null) return '--:--';
    final minutes = totalTimeSeconds! ~/ 60;
    final seconds = totalTimeSeconds! % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Record a quiz attempt
  Quiz recordAttempt({
    required int score,
    required int timeSeconds,
  }) {
    return copyWith(
      lastScore: score,
      lastAttemptDate: DateTime.now(),
      attemptCount: attemptCount + 1,
      bestScore: (bestScore == null || score > bestScore!) ? score : bestScore,
      totalTimeSeconds: timeSeconds,
    );
  }

  /// Create a copy with updated fields
  Quiz copyWith({
    String? id,
    String? examId,
    String? documentId,
    String? title,
    List<Question>? questions,
    DateTime? createdAt,
    int? lastScore,
    DateTime? lastAttemptDate,
    int? attemptCount,
    int? bestScore,
    int? totalTimeSeconds,
  }) {
    return Quiz(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      documentId: documentId ?? this.documentId,
      title: title ?? this.title,
      questions: questions ?? this.questions.map((q) => q.copyWith()).toList(),
      createdAt: createdAt ?? this.createdAt,
      lastScore: lastScore ?? this.lastScore,
      lastAttemptDate: lastAttemptDate ?? this.lastAttemptDate,
      attemptCount: attemptCount ?? this.attemptCount,
      bestScore: bestScore ?? this.bestScore,
      totalTimeSeconds: totalTimeSeconds ?? this.totalTimeSeconds,
    );
  }

  @override
  String toString() {
    return 'Quiz(id: $id, title: $title, questions: $questionCount)';
  }
}
