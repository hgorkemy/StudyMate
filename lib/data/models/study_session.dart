import 'package:hive/hive.dart';

part 'study_session.g.dart';

/// Type of study session
@HiveType(typeId: 9)
enum SessionType {
  @HiveField(0)
  pomodoro,

  @HiveField(1)
  quiz,

  @HiveField(2)
  flashcard,

  @HiveField(3)
  reading,
}

/// Represents a study session (Pomodoro, quiz, etc.)
@HiveType(typeId: 6)
class StudySession extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String? examId;

  @HiveField(2)
  final SessionType type;

  @HiveField(3)
  final DateTime startTime;

  @HiveField(4)
  DateTime? endTime;

  @HiveField(5)
  int durationMinutes;

  @HiveField(6)
  bool isCompleted;

  @HiveField(7)
  int xpEarned;

  @HiveField(8)
  String? notes;

  StudySession({
    required this.id,
    this.examId,
    required this.type,
    DateTime? startTime,
    this.endTime,
    this.durationMinutes = 0,
    this.isCompleted = false,
    this.xpEarned = 0,
    this.notes,
  }) : startTime = startTime ?? DateTime.now();

  /// Check if session is currently active
  bool get isActive => !isCompleted && endTime == null;

  /// Get actual duration if session has ended
  int get actualDurationMinutes {
    if (endTime == null) {
      return DateTime.now().difference(startTime).inMinutes;
    }
    return endTime!.difference(startTime).inMinutes;
  }

  /// Format duration as string
  String get formattedDuration {
    final minutes = isCompleted ? durationMinutes : actualDurationMinutes;
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours > 0) {
      return '${hours}s ${mins}dk';
    }
    return '${mins}dk';
  }

  /// Get session type display name
  String get typeDisplayName {
    switch (type) {
      case SessionType.pomodoro:
        return 'Pomodoro';
      case SessionType.quiz:
        return 'Quiz';
      case SessionType.flashcard:
        return 'Flashcard';
      case SessionType.reading:
        return 'Okuma';
    }
  }

  /// Complete the session
  StudySession complete({int? earnedXp}) {
    return copyWith(
      endTime: DateTime.now(),
      isCompleted: true,
      durationMinutes: actualDurationMinutes,
      xpEarned: earnedXp ?? xpEarned,
    );
  }

  /// Create a copy with updated fields
  StudySession copyWith({
    String? id,
    String? examId,
    SessionType? type,
    DateTime? startTime,
    DateTime? endTime,
    int? durationMinutes,
    bool? isCompleted,
    int? xpEarned,
    String? notes,
  }) {
    return StudySession(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      type: type ?? this.type,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
      xpEarned: xpEarned ?? this.xpEarned,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'StudySession(id: $id, type: $type, duration: $formattedDuration)';
  }
}
