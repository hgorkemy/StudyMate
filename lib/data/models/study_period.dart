import 'package:hive/hive.dart';

part 'study_period.g.dart';

/// Represents a study period (e.g., "2024 Spring Finals")
/// A period contains multiple exams/courses
@HiveType(typeId: 0)
class StudyPeriod extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final DateTime startDate;

  @HiveField(3)
  final DateTime endDate;

  @HiveField(4)
  bool isActive;

  @HiveField(5)
  bool isArchived;

  @HiveField(6)
  final List<String> examIds;

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8)
  DateTime? updatedAt;

  StudyPeriod({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.isArchived = false,
    List<String>? examIds,
    DateTime? createdAt,
    this.updatedAt,
  })  : examIds = examIds ?? [],
        createdAt = createdAt ?? DateTime.now();

  /// Calculate days remaining until end date
  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays;
  }

  /// Check if period is currently active (within date range)
  bool get isWithinDateRange {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  /// Calculate overall progress (0.0 - 1.0)
  double get dateProgress {
    final now = DateTime.now();
    if (now.isBefore(startDate)) return 0.0;
    if (now.isAfter(endDate)) return 1.0;
    final total = endDate.difference(startDate).inDays;
    final elapsed = now.difference(startDate).inDays;
    if (total == 0) return 1.0;
    return elapsed / total;
  }

  /// Create a copy with updated fields
  StudyPeriod copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    bool? isArchived,
    List<String>? examIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StudyPeriod(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      isArchived: isArchived ?? this.isArchived,
      examIds: examIds ?? List.from(this.examIds),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'StudyPeriod(id: $id, name: $name, exams: ${examIds.length})';
  }
}
