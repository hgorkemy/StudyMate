import 'package:hive/hive.dart';

part 'exam.g.dart';

/// Represents an exam or course within a study period
@HiveType(typeId: 1)
class Exam extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String periodId;

  @HiveField(2)
  final String subject;

  @HiveField(3)
  final DateTime examDate;

  @HiveField(4)
  final List<String> documentIds;

  @HiveField(5)
  final List<String> quizIds;

  @HiveField(6)
  final List<String> flashcardIds;

  @HiveField(7)
  double progress;

  @HiveField(8)
  int priority;

  @HiveField(9)
  final DateTime createdAt;

  @HiveField(10)
  DateTime? updatedAt;

  @HiveField(11)
  int colorIndex;

  @HiveField(12)
  String? notes;

  @HiveField(13)
  int totalStudyMinutes;

  Exam({
    required this.id,
    required this.periodId,
    required this.subject,
    required this.examDate,
    List<String>? documentIds,
    List<String>? quizIds,
    List<String>? flashcardIds,
    this.progress = 0.0,
    this.priority = 3,
    DateTime? createdAt,
    this.updatedAt,
    this.colorIndex = 0,
    this.notes,
    this.totalStudyMinutes = 0,
  })  : documentIds = documentIds ?? [],
        quizIds = quizIds ?? [],
        flashcardIds = flashcardIds ?? [],
        createdAt = createdAt ?? DateTime.now();

  /// Days remaining until exam
  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(examDate)) return 0;
    return examDate.difference(now).inDays;
  }

  /// Hours remaining until exam
  int get hoursRemaining {
    final now = DateTime.now();
    if (now.isAfter(examDate)) return 0;
    return examDate.difference(now).inHours;
  }

  /// Check if exam is today
  bool get isToday {
    final now = DateTime.now();
    return examDate.year == now.year &&
        examDate.month == now.month &&
        examDate.day == now.day;
  }

  /// Check if exam is past
  bool get isPast {
    return DateTime.now().isAfter(examDate);
  }

  /// Check if exam is urgent (within 3 days)
  bool get isUrgent => daysRemaining <= 3 && !isPast;

  /// Total materials count
  int get totalMaterials => documentIds.length + quizIds.length + flashcardIds.length;

  /// Study time formatted as hours and minutes
  String get formattedStudyTime {
    final hours = totalStudyMinutes ~/ 60;
    final minutes = totalStudyMinutes % 60;
    if (hours > 0) {
      return '${hours}s ${minutes}dk';
    }
    return '${minutes}dk';
  }

  /// Create a copy with updated fields
  Exam copyWith({
    String? id,
    String? periodId,
    String? subject,
    DateTime? examDate,
    List<String>? documentIds,
    List<String>? quizIds,
    List<String>? flashcardIds,
    double? progress,
    int? priority,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? colorIndex,
    String? notes,
    int? totalStudyMinutes,
  }) {
    return Exam(
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      subject: subject ?? this.subject,
      examDate: examDate ?? this.examDate,
      documentIds: documentIds ?? List.from(this.documentIds),
      quizIds: quizIds ?? List.from(this.quizIds),
      flashcardIds: flashcardIds ?? List.from(this.flashcardIds),
      progress: progress ?? this.progress,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      colorIndex: colorIndex ?? this.colorIndex,
      notes: notes ?? this.notes,
      totalStudyMinutes: totalStudyMinutes ?? this.totalStudyMinutes,
    );
  }

  @override
  String toString() {
    return 'Exam(id: $id, subject: $subject, daysRemaining: $daysRemaining)';
  }
}
