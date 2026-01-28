import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/study_period.dart';
import '../../data/models/exam.dart';

const _uuid = Uuid();

/// Provider for the periods Hive box
final periodsBoxProvider = Provider<Box<StudyPeriod>>((ref) {
  return Hive.box<StudyPeriod>(AppConstants.periodsBox);
});

/// Provider for the exams Hive box
final examsBoxProvider = Provider<Box<Exam>>((ref) {
  return Hive.box<Exam>(AppConstants.examsBox);
});

/// Provider for all study periods
final periodsProvider = StreamProvider<List<StudyPeriod>>((ref) async* {
  final box = ref.watch(periodsBoxProvider);

  // Initial load
  yield box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  // Listen for changes
  await for (final _ in box.watch()) {
    yield box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
});

/// Provider for the active period
final activePeriodProvider = Provider<StudyPeriod?>((ref) {
  final periodsAsync = ref.watch(periodsProvider);
  return periodsAsync.when(
    data: (periods) => periods.where((p) => p.isActive && !p.isArchived).firstOrNull,
    loading: () => null,
    error: (_, __) => null,
  );
});

/// Provider for archived periods
final archivedPeriodsProvider = Provider<List<StudyPeriod>>((ref) {
  final periodsAsync = ref.watch(periodsProvider);
  return periodsAsync.when(
    data: (periods) => periods.where((p) => p.isArchived).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Provider for exams by period
final examsByPeriodProvider = StreamProvider.family<List<Exam>, String>((ref, periodId) async* {
  final box = ref.watch(examsBoxProvider);

  // Initial load
  yield box.values.where((e) => e.periodId == periodId).toList()
    ..sort((a, b) => a.examDate.compareTo(b.examDate));

  // Listen for changes
  await for (final _ in box.watch()) {
    yield box.values.where((e) => e.periodId == periodId).toList()
      ..sort((a, b) => a.examDate.compareTo(b.examDate));
  }
});

/// Provider for a single exam
final examProvider = Provider.family<Exam?, String>((ref, examId) {
  final box = ref.watch(examsBoxProvider);
  return box.get(examId);
});

/// Period repository for CRUD operations
class PeriodRepository {
  final Box<StudyPeriod> _periodsBox;
  final Box<Exam> _examsBox;

  PeriodRepository(this._periodsBox, this._examsBox);

  /// Create a new period
  Future<StudyPeriod> createPeriod({
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    bool setActive = true,
  }) async {
    // If setActive, deactivate other periods
    if (setActive) {
      for (final period in _periodsBox.values) {
        if (period.isActive) {
          await _periodsBox.put(period.id, period.copyWith(isActive: false));
        }
      }
    }

    final period = StudyPeriod(
      id: _uuid.v4(),
      name: name,
      startDate: startDate,
      endDate: endDate,
      isActive: setActive,
    );

    await _periodsBox.put(period.id, period);
    return period;
  }

  /// Update a period
  Future<void> updatePeriod(StudyPeriod period) async {
    await _periodsBox.put(period.id, period);
  }

  /// Delete a period and its exams
  Future<void> deletePeriod(String periodId) async {
    final period = _periodsBox.get(periodId);
    if (period != null) {
      // Delete all exams in this period
      for (final examId in period.examIds) {
        await _examsBox.delete(examId);
      }
      await _periodsBox.delete(periodId);
    }
  }

  /// Archive a period
  Future<void> archivePeriod(String periodId) async {
    final period = _periodsBox.get(periodId);
    if (period != null) {
      await _periodsBox.put(
        periodId,
        period.copyWith(isArchived: true, isActive: false),
      );
    }
  }

  /// Set active period
  Future<void> setActivePeriod(String periodId) async {
    // Deactivate all periods
    for (final period in _periodsBox.values) {
      if (period.isActive) {
        await _periodsBox.put(period.id, period.copyWith(isActive: false));
      }
    }

    // Activate the selected period
    final period = _periodsBox.get(periodId);
    if (period != null) {
      await _periodsBox.put(periodId, period.copyWith(isActive: true));
    }
  }

  /// Add exam to period
  Future<Exam> addExam({
    required String periodId,
    required String subject,
    required DateTime examDate,
    int priority = 3,
    int colorIndex = 0,
  }) async {
    final exam = Exam(
      id: _uuid.v4(),
      periodId: periodId,
      subject: subject,
      examDate: examDate,
      priority: priority,
      colorIndex: colorIndex,
    );

    await _examsBox.put(exam.id, exam);

    // Update period's exam list
    final period = _periodsBox.get(periodId);
    if (period != null) {
      final updatedExamIds = [...period.examIds, exam.id];
      await _periodsBox.put(
        periodId,
        period.copyWith(examIds: updatedExamIds),
      );
    }

    return exam;
  }

  /// Update exam
  Future<void> updateExam(Exam exam) async {
    await _examsBox.put(exam.id, exam);
  }

  /// Delete exam
  Future<void> deleteExam(String examId) async {
    final exam = _examsBox.get(examId);
    if (exam != null) {
      // Remove from period's exam list
      final period = _periodsBox.get(exam.periodId);
      if (period != null) {
        final updatedExamIds = period.examIds.where((id) => id != examId).toList();
        await _periodsBox.put(
          exam.periodId,
          period.copyWith(examIds: updatedExamIds),
        );
      }
      await _examsBox.delete(examId);
    }
  }
}

/// Provider for period repository
final periodRepositoryProvider = Provider<PeriodRepository>((ref) {
  final periodsBox = ref.watch(periodsBoxProvider);
  final examsBox = ref.watch(examsBoxProvider);
  return PeriodRepository(periodsBox, examsBox);
});
