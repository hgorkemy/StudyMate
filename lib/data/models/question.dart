import 'package:hive/hive.dart';

part 'question.g.dart';

/// Represents a quiz question with multiple choice options
@HiveType(typeId: 4)
class Question extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String questionText;

  @HiveField(2)
  final List<String> options;

  @HiveField(3)
  final int correctAnswer;

  @HiveField(4)
  String? explanation;

  @HiveField(5)
  int difficulty;

  @HiveField(6)
  int timesAnswered;

  @HiveField(7)
  int timesCorrect;

  Question({
    required this.id,
    required this.questionText,
    required this.options,
    required this.correctAnswer,
    this.explanation,
    this.difficulty = 3,
    this.timesAnswered = 0,
    this.timesCorrect = 0,
  });

  /// Check if an answer is correct
  bool isCorrect(int selectedAnswer) => selectedAnswer == correctAnswer;

  /// Get the correct option text
  String get correctOptionText => options[correctAnswer];

  /// Calculate success rate (0.0 - 1.0)
  double get successRate {
    if (timesAnswered == 0) return 0.0;
    return timesCorrect / timesAnswered;
  }

  /// Record an answer attempt
  Question recordAnswer(bool wasCorrect) {
    return copyWith(
      timesAnswered: timesAnswered + 1,
      timesCorrect: wasCorrect ? timesCorrect + 1 : timesCorrect,
    );
  }

  /// Create a copy with updated fields
  Question copyWith({
    String? id,
    String? questionText,
    List<String>? options,
    int? correctAnswer,
    String? explanation,
    int? difficulty,
    int? timesAnswered,
    int? timesCorrect,
  }) {
    return Question(
      id: id ?? this.id,
      questionText: questionText ?? this.questionText,
      options: options ?? List.from(this.options),
      correctAnswer: correctAnswer ?? this.correctAnswer,
      explanation: explanation ?? this.explanation,
      difficulty: difficulty ?? this.difficulty,
      timesAnswered: timesAnswered ?? this.timesAnswered,
      timesCorrect: timesCorrect ?? this.timesCorrect,
    );
  }

  /// Create from JSON (AI response parsing)
  factory Question.fromJson(Map<String, dynamic> json, String id) {
    return Question(
      id: id,
      questionText: json['question'] as String? ?? '',
      options: (json['options'] as List<dynamic>?)?.cast<String>() ?? [],
      correctAnswer: json['correctAnswer'] as int? ?? 0,
      explanation: json['explanation'] as String?,
      difficulty: json['difficulty'] as int? ?? 3,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'question': questionText,
      'options': options,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
      'difficulty': difficulty,
    };
  }

  @override
  String toString() {
    return 'Question(id: $id, difficulty: $difficulty)';
  }
}
