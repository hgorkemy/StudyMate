import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/period/create_period_screen.dart';
import '../../presentation/screens/period/period_detail_screen.dart';
import '../../presentation/screens/exam/exam_detail_screen.dart';
import '../../presentation/screens/quiz/quiz_screen.dart';
import '../../presentation/screens/quiz/quiz_result_screen.dart';
import '../../presentation/screens/pomodoro/pomodoro_screen.dart';
import '../../presentation/screens/stats/stats_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/flashcard/flashcard_study_screen.dart';

/// Route names
class AppRoutes {
  static const home = '/';
  static const createPeriod = '/period/create';
  static const periodDetail = '/period/:id';
  static const examDetail = '/exam/:id';
  static const quiz = '/quiz/:id';
  static const quizResult = '/quiz/:id/result';
  static const flashcardStudy = '/flashcard/:examId/study';
  static const pomodoro = '/pomodoro';
  static const stats = '/stats';
  static const settings = '/settings';
}

/// Router provider
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: true,
    routes: [
      // Home
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),

      // Period routes
      GoRoute(
        path: AppRoutes.createPeriod,
        name: 'createPeriod',
        builder: (context, state) => const CreatePeriodScreen(),
      ),
      GoRoute(
        path: '/period/:id',
        name: 'periodDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PeriodDetailScreen(periodId: id);
        },
      ),

      // Exam routes
      GoRoute(
        path: '/exam/:id',
        name: 'examDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ExamDetailScreen(examId: id);
        },
      ),

      // Quiz routes
      GoRoute(
        path: '/quiz/:id',
        name: 'quiz',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return QuizScreen(quizId: id);
        },
      ),
      GoRoute(
        path: '/quiz/:id/result',
        name: 'quizResult',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>?;
          return QuizResultScreen(
            quizId: id,
            score: extra?['score'] ?? 0,
            totalQuestions: extra?['totalQuestions'] ?? 0,
            timeSeconds: extra?['timeSeconds'] ?? 0,
          );
        },
      ),

      // Flashcard Study
      GoRoute(
        path: '/flashcard/:examId/study',
        name: 'flashcardStudy',
        builder: (context, state) {
          final examId = state.pathParameters['examId']!;
          return FlashcardStudyScreen(examId: examId);
        },
      ),

      // Pomodoro
      GoRoute(
        path: AppRoutes.pomodoro,
        name: 'pomodoro',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return PomodoroScreen(examId: extra?['examId']);
        },
      ),

      // Stats
      GoRoute(
        path: AppRoutes.stats,
        name: 'stats',
        builder: (context, state) => const StatsScreen(),
      ),

      // Settings
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Sayfa bulunamadi',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.uri.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Ana Sayfaya Don'),
            ),
          ],
        ),
      ),
    ),
  );
});

/// Extension for easy navigation
/// Using push() to maintain navigation stack for back button support
extension GoRouterExtension on BuildContext {
  void goToHome() => go(AppRoutes.home);
  void goToCreatePeriod() => push(AppRoutes.createPeriod);
  void goToPeriodDetail(String id) => push('/period/$id');
  void goToExamDetail(String id) => push('/exam/$id');
  void goToQuiz(String id) => push('/quiz/$id');
  void goToQuizResult(String id, int score, int totalQuestions, int timeSeconds) {
    push('/quiz/$id/result', extra: {
      'score': score,
      'totalQuestions': totalQuestions,
      'timeSeconds': timeSeconds,
    });
  }
  void goToPomodoro({String? examId}) => push(AppRoutes.pomodoro, extra: {'examId': examId});
  void goToFlashcardStudy(String examId) => push('/flashcard/$examId/study');
  void goToStats() => push(AppRoutes.stats);
  void goToSettings() => push(AppRoutes.settings);
}
