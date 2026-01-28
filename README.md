# StudyMate

A comprehensive study companion app built with Flutter to help students study more efficiently and stay motivated.

## Features

### PDF Document Management
- Upload and organize PDF study materials per subject
- Extract text content from PDFs for AI-powered features
- View and manage documents within each subject

### AI-Powered Study Tools
- **Quiz Generation**: Automatically generate multiple-choice quizzes from your PDF content using Google Gemini AI
- **Flashcard Creation**: AI generates flashcards with questions and answers from your study materials
- **Smart Summaries**: Get concise summaries of your documents to review key concepts quickly

### Pomodoro Timer
- Classic Pomodoro technique: 25 min work + 5 min break
- 4 rounds complete a session, followed by a 15-minute long break
- Track daily study sessions and total study time
- Background notifications when timer completes

### Gamification & Progress Tracking
- **Level System**: Earn points and level up by studying
  - Pomodoro session completion: 10 points
  - Quiz correct answers: 2 points each
  - Flashcard reviews: 1 point each
  - 50 points = 1 level
- **Daily Streaks**: Track consecutive study days
- **Subject Statistics**: View quiz success rates and flashcard mastery per subject

### Subject Management
- Create subjects with custom colors
- Set exam dates with countdown display
- Track progress for each subject independently

## Screenshots

*Coming soon*

## Tech Stack

- **Framework**: Flutter 3.x
- **State Management**: Riverpod
- **Local Database**: Hive
- **Navigation**: GoRouter
- **AI Integration**: Google Gemini API
- **PDF Processing**: Syncfusion Flutter PDF

## Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK
- iOS: Xcode 14+ (for iOS development)
- Android: Android Studio with SDK 23+ (for Android development)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/studymate.git
cd studymate
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
# For iOS
flutter run -d ios

# For Android
flutter run -d android

# For macOS
flutter run -d macos
```

### AI Features Setup (Optional)

To enable AI-powered features (quiz generation, flashcards, summaries):

1. Get a free API key from [Google AI Studio](https://makersuite.google.com/app/apikey)
2. In the app, go to Settings > API Key
3. Enter your Gemini API key

*Note: AI features are optional. The app works fully without them.*

## Platform Support

| Platform | Minimum Version | Status |
|----------|-----------------|--------|
| iOS | 13.0 | Supported |
| Android | 6.0 (API 23) | Supported |
| macOS | 10.14 | Supported |

## Permissions

### iOS
- Document folder access (PDF selection)
- Notifications (Pomodoro timer alerts)
- Background fetch (notification delivery)

### Android
- Internet (AI features)
- Storage (PDF files)
- Notifications (Pomodoro timer alerts)
- Exact alarms (scheduled notifications)

## Project Structure

```
lib/
├── core/
│   ├── constants/      # App constants, colors, themes
│   └── routes/         # Navigation configuration
├── data/
│   ├── models/         # Data models (Exam, Quiz, Flashcard, etc.)
│   ├── repositories/   # Data access layer
│   └── services/       # AI service, PDF service
└── presentation/
    ├── providers/      # Riverpod providers
    └── screens/        # UI screens
        ├── home/
        ├── exam/
        ├── quiz/
        ├── flashcard/
        ├── pomodoro/
        └── settings/
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [Flutter](https://flutter.dev/) - UI framework
- [Riverpod](https://riverpod.dev/) - State management
- [Google Gemini](https://ai.google.dev/) - AI capabilities
- [Hive](https://docs.hivedb.dev/) - Local database
