import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/exam.dart';

const _uuid = Uuid();

/// Provider for the exams Hive box
final examsBoxProvider = Provider<Box<Exam>>((ref) {
  return Hive.box<Exam>(AppConstants.examsBox);
});

/// Provider for all exams (sorted by exam date)
final allExamsProvider = StreamProvider<List<Exam>>((ref) async* {
  final box = ref.watch(examsBoxProvider);

  // Initial load
  yield box.values.toList()..sort((a, b) => a.examDate.compareTo(b.examDate));

  // Listen for changes
  await for (final _ in box.watch()) {
    yield box.values.toList()..sort((a, b) => a.examDate.compareTo(b.examDate));
  }
});

/// Provider for a single exam by ID
final examByIdProvider = Provider.family<Exam?, String>((ref, examId) {
  final box = ref.watch(examsBoxProvider);
  return box.get(examId);
});

/// Provider for upcoming exams (not past)
final upcomingExamsProvider = Provider<List<Exam>>((ref) {
  final examsAsync = ref.watch(allExamsProvider);
  return examsAsync.when(
    data: (exams) => exams.where((e) => !e.isPast).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Provider for urgent exams (within 3 days)
final urgentExamsProvider = Provider<List<Exam>>((ref) {
  final examsAsync = ref.watch(allExamsProvider);
  return examsAsync.when(
    data: (exams) => exams.where((e) => e.isUrgent).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Exam repository for CRUD operations (simplified, no period dependency)
class ExamRepository {
  final Box<Exam> _examsBox;

  ExamRepository(this._examsBox);

  /// Create a new exam
  Future<Exam> createExam({
    required String subject,
    required DateTime examDate,
    int priority = 3,
    int colorIndex = 0,
    String? notes,
  }) async {
    final exam = Exam(
      id: _uuid.v4(),
      periodId: '', // No longer used
      subject: subject,
      examDate: examDate,
      priority: priority,
      colorIndex: colorIndex,
      notes: notes,
    );

    await _examsBox.put(exam.id, exam);
    return exam;
  }

  /// Update an exam
  Future<void> updateExam(Exam exam) async {
    await _examsBox.put(exam.id, exam.copyWith(updatedAt: DateTime.now()));
  }

  /// Delete an exam
  Future<void> deleteExam(String examId) async {
    await _examsBox.delete(examId);
  }

  /// Get exam by ID
  Exam? getExam(String examId) {
    return _examsBox.get(examId);
  }

  /// Add document to exam
  Future<void> addDocumentToExam(String examId, String documentId) async {
    final exam = _examsBox.get(examId);
    if (exam != null) {
      final updatedDocIds = [...exam.documentIds, documentId];
      await _examsBox.put(
        examId,
        exam.copyWith(documentIds: updatedDocIds),
      );
    }
  }

  /// Remove document from exam
  Future<void> removeDocumentFromExam(String examId, String documentId) async {
    final exam = _examsBox.get(examId);
    if (exam != null) {
      final updatedDocIds = exam.documentIds.where((id) => id != documentId).toList();
      await _examsBox.put(
        examId,
        exam.copyWith(documentIds: updatedDocIds),
      );
    }
  }

  /// Add quiz to exam
  Future<void> addQuizToExam(String examId, String quizId) async {
    final exam = _examsBox.get(examId);
    if (exam != null) {
      final updatedQuizIds = [...exam.quizIds, quizId];
      await _examsBox.put(
        examId,
        exam.copyWith(quizIds: updatedQuizIds),
      );
    }
  }

  /// Update study time
  Future<void> addStudyTime(String examId, int minutes) async {
    final exam = _examsBox.get(examId);
    if (exam != null) {
      await _examsBox.put(
        examId,
        exam.copyWith(totalStudyMinutes: exam.totalStudyMinutes + minutes),
      );
    }
  }

  /// Update progress
  Future<void> updateProgress(String examId, double progress) async {
    final exam = _examsBox.get(examId);
    if (exam != null) {
      await _examsBox.put(
        examId,
        exam.copyWith(progress: progress.clamp(0.0, 1.0)),
      );
    }
  }
}

/// Provider for exam repository
final examRepositoryProvider = Provider<ExamRepository>((ref) {
  final examsBox = ref.watch(examsBoxProvider);
  return ExamRepository(examsBox);
});
