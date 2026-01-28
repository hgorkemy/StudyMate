import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'data/models/models.dart';
import 'core/constants/app_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize date formatting for Turkish locale
  await initializeDateFormatting('tr_TR', null);

  // Load environment variables
  await dotenv.load(fileName: '.env');

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  _registerAdapters();

  // Open Hive boxes
  await _openBoxes();

  runApp(
    const ProviderScope(
      child: StudyMateApp(),
    ),
  );
}

/// Register all Hive type adapters
void _registerAdapters() {
  Hive.registerAdapter(StudyPeriodAdapter());
  Hive.registerAdapter(ExamAdapter());
  Hive.registerAdapter(DocumentAdapter());
  Hive.registerAdapter(QuizAdapter());
  Hive.registerAdapter(QuestionAdapter());
  Hive.registerAdapter(FlashcardAdapter());
  Hive.registerAdapter(StudySessionAdapter());
  Hive.registerAdapter(SessionTypeAdapter());
  Hive.registerAdapter(UserStatsAdapter());
  Hive.registerAdapter(BadgeAdapter());
  Hive.registerAdapter(BadgeCategoryAdapter());
}

/// Open all required Hive boxes
Future<void> _openBoxes() async {
  await Hive.openBox<StudyPeriod>(AppConstants.periodsBox);
  await Hive.openBox<Exam>(AppConstants.examsBox);
  await Hive.openBox<Document>(AppConstants.documentsBox);
  await Hive.openBox<Quiz>(AppConstants.quizzesBox);
  await Hive.openBox<Flashcard>(AppConstants.flashcardsBox);
  await Hive.openBox<StudySession>(AppConstants.sessionsBox);
  await Hive.openBox<UserStats>(AppConstants.statsBox);
  await Hive.openBox<Badge>(AppConstants.badgesBox);
  await Hive.openBox(AppConstants.settingsBox);
}
