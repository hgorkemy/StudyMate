/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const appName = 'StudyMate';
  static const appVersion = '1.0.0';

  // Hive Box Names
  static const periodsBox = 'periods';
  static const examsBox = 'exams';
  static const documentsBox = 'documents';
  static const quizzesBox = 'quizzes';
  static const flashcardsBox = 'flashcards';
  static const sessionsBox = 'sessions';
  static const statsBox = 'stats';
  static const badgesBox = 'badges';
  static const settingsBox = 'settings';

  // Pomodoro Defaults
  static const defaultWorkDuration = 25; // minutes
  static const defaultShortBreak = 5; // minutes
  static const defaultLongBreak = 15; // minutes
  static const sessionsBeforeLongBreak = 4;

  // Gamification - Level Points
  static const pointsPerPomodoroSession = 10; // 1 completed pomodoro session = 10 points
  static const pointsPerCorrectAnswer = 2; // 1 correct quiz answer = 2 points
  static const pointsPerFlashcardReview = 1; // 1 flashcard review = 1 point
  static const pointsPerLevel = 50; // 50 points = 1 level

  // Legacy XP (for backwards compatibility)
  static const xpPerQuizQuestion = 2;
  static const xpPerQuizCompletion = 10;
  static const xpPerPomodoroSession = 5;
  static const xpPerDailyGoal = 20;
  static const xpPerLevel = 100;
  static const sessionsPerLevel = 5;

  // AI Rate Limiting
  static const dailyFreeAILimit = 5;
  static const geminiModel = 'gemini-1.5-flash';

  // Quiz Settings
  static const defaultQuestionCount = 10;
  static const optionsPerQuestion = 4;
  static const minDifficulty = 1;
  static const maxDifficulty = 5;

  // UI Settings
  static const defaultAnimationDuration = Duration(milliseconds: 300);
  static const fastAnimationDuration = Duration(milliseconds: 150);
  static const slowAnimationDuration = Duration(milliseconds: 500);
  static const pageTransitionDuration = Duration(milliseconds: 350);

  // Padding & Spacing
  static const paddingXS = 4.0;
  static const paddingS = 8.0;
  static const paddingM = 16.0;
  static const paddingL = 24.0;
  static const paddingXL = 32.0;

  // Border Radius
  static const radiusS = 8.0;
  static const radiusM = 12.0;
  static const radiusL = 16.0;
  static const radiusXL = 24.0;

  // Elevation
  static const elevationS = 2.0;
  static const elevationM = 4.0;
  static const elevationL = 8.0;

  // Streak
  static const streakResetHour = 4; // Reset streak check at 4 AM

  // Storage Keys
  static const keyApiKey = 'gemini_api_key';
  static const keyThemeMode = 'theme_mode';
  static const keyOnboardingComplete = 'onboarding_complete';
  static const keyLastActiveDate = 'last_active_date';
  static const keyDailyAIUsage = 'daily_ai_usage';
  static const keyDailyAIUsageDate = 'daily_ai_usage_date';
}
