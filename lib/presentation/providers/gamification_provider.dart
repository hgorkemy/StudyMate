import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/user_stats.dart';
import '../../data/models/badge.dart';

/// Provider for the user stats Hive box
final userStatsBoxProvider = Provider<Box<UserStats>>((ref) {
  return Hive.box<UserStats>(AppConstants.statsBox);
});

/// Provider for the current user stats
final userStatsProvider = StateNotifierProvider<UserStatsNotifier, UserStats>((ref) {
  final box = ref.watch(userStatsBoxProvider);
  return UserStatsNotifier(box);
});

/// Notifier for managing user stats
class UserStatsNotifier extends StateNotifier<UserStats> {
  final Box<UserStats> _box;
  static const String _defaultUserId = 'default_user';

  UserStatsNotifier(this._box) : super(_loadOrCreateStats(_box));

  static UserStats _loadOrCreateStats(Box<UserStats> box) {
    final stats = box.get(_defaultUserId);
    if (stats != null) {
      return stats;
    }
    // Create default stats
    final newStats = UserStats(id: _defaultUserId);
    box.put(_defaultUserId, newStats);
    return newStats;
  }

  /// Add XP to user
  Future<void> addXp(int xp) async {
    final oldLevel = state.level;
    state = state.addXp(xp);
    await _box.put(_defaultUserId, state);

    // Check for level up
    if (state.level > oldLevel) {
      _checkLevelBadges();
    }
  }

  /// Record a quiz completion
  Future<void> recordQuiz({
    required int correctAnswers,
    required int totalQuestions,
  }) async {
    state = state.recordQuiz(
      correctAnswers: correctAnswers,
      totalQuestions: totalQuestions,
    );
    await _box.put(_defaultUserId, state);

    // Check badges
    _checkQuizBadges(correctAnswers, totalQuestions);
  }

  /// Record a Pomodoro session
  Future<void> recordPomodoro(int minutes) async {
    state = state.recordPomodoro(minutes);
    await _box.put(_defaultUserId, state);

    // Check badges
    _checkStudyBadges();
    _checkStreakBadges();
  }

  /// Record flashcard review
  Future<void> recordFlashcard() async {
    state = state.recordFlashcard();
    await _box.put(_defaultUserId, state);
  }

  /// Check and award quiz-related badges
  void _checkQuizBadges(int correctAnswers, int totalQuestions) {
    // First quiz badge
    if (state.totalQuizzesTaken >= 1 && !state.earnedBadgeIds.contains('first_quiz')) {
      _earnBadge('first_quiz');
    }

    // 10 quizzes badge
    if (state.totalQuizzesTaken >= 10 && !state.earnedBadgeIds.contains('quiz_10')) {
      _earnBadge('quiz_10');
    }

    // 50 quizzes badge
    if (state.totalQuizzesTaken >= 50 && !state.earnedBadgeIds.contains('quiz_50')) {
      _earnBadge('quiz_50');
    }

    // Perfect quiz badge
    if (correctAnswers == totalQuestions && totalQuestions > 0 &&
        !state.earnedBadgeIds.contains('perfect_quiz')) {
      _earnBadge('perfect_quiz');
    }
  }

  /// Check and award streak badges
  void _checkStreakBadges() {
    if (state.currentStreak >= 3 && !state.earnedBadgeIds.contains('streak_3')) {
      _earnBadge('streak_3');
    }
    if (state.currentStreak >= 7 && !state.earnedBadgeIds.contains('streak_7')) {
      _earnBadge('streak_7');
    }
    if (state.currentStreak >= 30 && !state.earnedBadgeIds.contains('streak_30')) {
      _earnBadge('streak_30');
    }
  }

  /// Check and award study badges
  void _checkStudyBadges() {
    // Pomodoro badges
    if (state.totalPomodoroSessions >= 10 && !state.earnedBadgeIds.contains('pomodoro_10')) {
      _earnBadge('pomodoro_10');
    }

    // Study time badges
    if (state.totalStudyMinutes >= 60 && !state.earnedBadgeIds.contains('study_hour')) {
      _earnBadge('study_hour');
    }
    if (state.totalStudyMinutes >= 600 && !state.earnedBadgeIds.contains('study_10_hours')) {
      _earnBadge('study_10_hours');
    }
  }

  /// Check and award level badges
  void _checkLevelBadges() {
    if (state.level >= 5 && !state.earnedBadgeIds.contains('level_5')) {
      _earnBadge('level_5');
    }
    if (state.level >= 10 && !state.earnedBadgeIds.contains('level_10')) {
      _earnBadge('level_10');
    }
    if (state.level >= 25 && !state.earnedBadgeIds.contains('level_25')) {
      _earnBadge('level_25');
    }
  }

  /// Earn a badge
  Future<void> _earnBadge(String badgeId) async {
    final badge = Badge.defaultBadges.firstWhere(
      (b) => b.id == badgeId,
      orElse: () => throw Exception('Badge not found: $badgeId'),
    );

    state = state.earnBadge(badgeId).addXp(badge.xpReward);
    await _box.put(_defaultUserId, state);
  }

  /// Get all badges with their earned status
  List<Badge> getAllBadges() {
    return Badge.defaultBadges.map((badge) {
      return badge.copyWith(
        isEarned: state.earnedBadgeIds.contains(badge.id),
      );
    }).toList();
  }

  /// Get earned badges
  List<Badge> getEarnedBadges() {
    return Badge.defaultBadges
        .where((badge) => state.earnedBadgeIds.contains(badge.id))
        .map((badge) => badge.copyWith(isEarned: true))
        .toList();
  }
}

/// Provider for all badges with their status
final allBadgesProvider = Provider<List<Badge>>((ref) {
  final statsNotifier = ref.watch(userStatsProvider.notifier);
  return statsNotifier.getAllBadges();
});

/// Provider for earned badges only
final earnedBadgesProvider = Provider<List<Badge>>((ref) {
  final statsNotifier = ref.watch(userStatsProvider.notifier);
  return statsNotifier.getEarnedBadges();
});

/// Provider for user level
final userLevelProvider = Provider<int>((ref) {
  final stats = ref.watch(userStatsProvider);
  return stats.level;
});

/// Provider for XP progress in current level
final levelProgressProvider = Provider<double>((ref) {
  final stats = ref.watch(userStatsProvider);
  return stats.levelProgress;
});

/// Provider for current streak
final currentStreakProvider = Provider<int>((ref) {
  final stats = ref.watch(userStatsProvider);
  return stats.currentStreak;
});
