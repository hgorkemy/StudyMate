import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';

part 'user_stats.g.dart';

/// User statistics and gamification data
@HiveType(typeId: 7)
class UserStats extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  int totalXp;

  @HiveField(2)
  int currentStreak;

  @HiveField(3)
  int longestStreak;

  @HiveField(4)
  DateTime? lastActiveDate;

  @HiveField(5)
  int totalStudyMinutes;

  @HiveField(6)
  int totalQuizzesTaken;

  @HiveField(7)
  int totalQuestionsAnswered;

  @HiveField(8)
  int totalCorrectAnswers;

  @HiveField(9)
  int totalPomodoroSessions;

  @HiveField(10)
  int totalFlashcardsReviewed;

  @HiveField(11)
  List<String> earnedBadgeIds;

  @HiveField(12)
  Map<String, int> dailyXpHistory;

  UserStats({
    required this.id,
    this.totalXp = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActiveDate,
    this.totalStudyMinutes = 0,
    this.totalQuizzesTaken = 0,
    this.totalQuestionsAnswered = 0,
    this.totalCorrectAnswers = 0,
    this.totalPomodoroSessions = 0,
    this.totalFlashcardsReviewed = 0,
    List<String>? earnedBadgeIds,
    Map<String, int>? dailyXpHistory,
  })  : earnedBadgeIds = earnedBadgeIds ?? [],
        dailyXpHistory = dailyXpHistory ?? {};

  /// Calculate total level points
  int get totalLevelPoints {
    final pomodoroPoints = totalPomodoroSessions * AppConstants.pointsPerPomodoroSession;
    final quizPoints = totalCorrectAnswers * AppConstants.pointsPerCorrectAnswer;
    final flashcardPoints = totalFlashcardsReviewed * AppConstants.pointsPerFlashcardReview;
    return pomodoroPoints + quizPoints + flashcardPoints;
  }

  /// Calculate current level (based on total points)
  int get level => (totalLevelPoints / AppConstants.pointsPerLevel).floor() + 1;

  /// Points needed for next level
  int get pointsForNextLevel => level * AppConstants.pointsPerLevel;

  /// Current points progress within level
  int get pointsInCurrentLevel => totalLevelPoints % AppConstants.pointsPerLevel;

  /// Progress to next level (0.0 - 1.0)
  double get levelProgress => pointsInCurrentLevel / AppConstants.pointsPerLevel;

  /// Points breakdown for info display
  int get pomodoroPoints => totalPomodoroSessions * AppConstants.pointsPerPomodoroSession;
  int get quizPoints => totalCorrectAnswers * AppConstants.pointsPerCorrectAnswer;
  int get flashcardPoints => totalFlashcardsReviewed * AppConstants.pointsPerFlashcardReview;

  /// Quiz success rate
  double get quizSuccessRate {
    if (totalQuestionsAnswered == 0) return 0.0;
    return totalCorrectAnswers / totalQuestionsAnswered;
  }

  /// Formatted study time
  String get formattedStudyTime {
    final hours = totalStudyMinutes ~/ 60;
    final minutes = totalStudyMinutes % 60;
    if (hours > 0) {
      return '${hours}s ${minutes}dk';
    }
    return '${minutes}dk';
  }

  /// Check and update streak
  UserStats checkStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (lastActiveDate == null) {
      // First activity
      return copyWith(
        currentStreak: 1,
        lastActiveDate: today,
        longestStreak: 1,
      );
    }

    final lastDate = DateTime(
      lastActiveDate!.year,
      lastActiveDate!.month,
      lastActiveDate!.day,
    );

    final difference = today.difference(lastDate).inDays;

    if (difference == 0) {
      // Same day, no change
      return this;
    } else if (difference == 1) {
      // Consecutive day, increase streak
      final newStreak = currentStreak + 1;
      return copyWith(
        currentStreak: newStreak,
        lastActiveDate: today,
        longestStreak: newStreak > longestStreak ? newStreak : longestStreak,
      );
    } else {
      // Streak broken, reset to 1
      return copyWith(
        currentStreak: 1,
        lastActiveDate: today,
      );
    }
  }

  /// Add XP and update stats
  UserStats addXp(int xp) {
    final now = DateTime.now();
    final dateKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final updatedHistory = Map<String, int>.from(dailyXpHistory);
    updatedHistory[dateKey] = (updatedHistory[dateKey] ?? 0) + xp;

    return copyWith(
      totalXp: totalXp + xp,
      dailyXpHistory: updatedHistory,
    ).checkStreak();
  }

  /// Record quiz completion
  UserStats recordQuiz({
    required int correctAnswers,
    required int totalQuestions,
  }) {
    final xp = (correctAnswers * AppConstants.xpPerQuizQuestion) +
        AppConstants.xpPerQuizCompletion;

    return copyWith(
      totalQuizzesTaken: totalQuizzesTaken + 1,
      totalQuestionsAnswered: totalQuestionsAnswered + totalQuestions,
      totalCorrectAnswers: totalCorrectAnswers + correctAnswers,
    ).addXp(xp);
  }

  /// Record Pomodoro session
  UserStats recordPomodoro(int minutes) {
    return copyWith(
      totalPomodoroSessions: totalPomodoroSessions + 1,
      totalStudyMinutes: totalStudyMinutes + minutes,
    ).addXp(AppConstants.xpPerPomodoroSession);
  }

  /// Record flashcard review
  UserStats recordFlashcard() {
    return copyWith(
      totalFlashcardsReviewed: totalFlashcardsReviewed + 1,
    );
  }

  /// Earn a badge
  UserStats earnBadge(String badgeId) {
    if (earnedBadgeIds.contains(badgeId)) return this;
    return copyWith(
      earnedBadgeIds: [...earnedBadgeIds, badgeId],
    );
  }

  /// Create a copy with updated fields
  UserStats copyWith({
    String? id,
    int? totalXp,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastActiveDate,
    int? totalStudyMinutes,
    int? totalQuizzesTaken,
    int? totalQuestionsAnswered,
    int? totalCorrectAnswers,
    int? totalPomodoroSessions,
    int? totalFlashcardsReviewed,
    List<String>? earnedBadgeIds,
    Map<String, int>? dailyXpHistory,
  }) {
    return UserStats(
      id: id ?? this.id,
      totalXp: totalXp ?? this.totalXp,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      totalStudyMinutes: totalStudyMinutes ?? this.totalStudyMinutes,
      totalQuizzesTaken: totalQuizzesTaken ?? this.totalQuizzesTaken,
      totalQuestionsAnswered: totalQuestionsAnswered ?? this.totalQuestionsAnswered,
      totalCorrectAnswers: totalCorrectAnswers ?? this.totalCorrectAnswers,
      totalPomodoroSessions: totalPomodoroSessions ?? this.totalPomodoroSessions,
      totalFlashcardsReviewed: totalFlashcardsReviewed ?? this.totalFlashcardsReviewed,
      earnedBadgeIds: earnedBadgeIds ?? List.from(this.earnedBadgeIds),
      dailyXpHistory: dailyXpHistory ?? Map.from(this.dailyXpHistory),
    );
  }

  @override
  String toString() {
    return 'UserStats(level: $level, xp: $totalXp, streak: $currentStreak)';
  }
}
