import 'package:hive/hive.dart';

part 'badge.g.dart';

/// Badge category
@HiveType(typeId: 10)
enum BadgeCategory {
  @HiveField(0)
  quiz,

  @HiveField(1)
  streak,

  @HiveField(2)
  study,

  @HiveField(3)
  level,

  @HiveField(4)
  special,
}

/// Represents an achievement badge
@HiveType(typeId: 8)
class Badge extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String icon;

  @HiveField(4)
  final BadgeCategory category;

  @HiveField(5)
  final int requiredValue;

  @HiveField(6)
  bool isEarned;

  @HiveField(7)
  DateTime? earnedAt;

  @HiveField(8)
  int xpReward;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.requiredValue,
    this.isEarned = false,
    this.earnedAt,
    this.xpReward = 50,
  });

  /// Mark badge as earned
  Badge earn() {
    return copyWith(
      isEarned: true,
      earnedAt: DateTime.now(),
    );
  }

  /// Create a copy with updated fields
  Badge copyWith({
    String? id,
    String? name,
    String? description,
    String? icon,
    BadgeCategory? category,
    int? requiredValue,
    bool? isEarned,
    DateTime? earnedAt,
    int? xpReward,
  }) {
    return Badge(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      category: category ?? this.category,
      requiredValue: requiredValue ?? this.requiredValue,
      isEarned: isEarned ?? this.isEarned,
      earnedAt: earnedAt ?? this.earnedAt,
      xpReward: xpReward ?? this.xpReward,
    );
  }

  @override
  String toString() {
    return 'Badge(id: $id, name: $name, earned: $isEarned)';
  }

  /// Predefined badges
  static List<Badge> get defaultBadges => [
        // Quiz badges
        Badge(
          id: 'first_quiz',
          name: 'Ilk Adim',
          description: 'Ilk quizini tamamla',
          icon: '🎯',
          category: BadgeCategory.quiz,
          requiredValue: 1,
          xpReward: 25,
        ),
        Badge(
          id: 'quiz_10',
          name: 'Quiz Ustasi',
          description: '10 quiz tamamla',
          icon: '📝',
          category: BadgeCategory.quiz,
          requiredValue: 10,
          xpReward: 100,
        ),
        Badge(
          id: 'quiz_50',
          name: 'Quiz Efsanesi',
          description: '50 quiz tamamla',
          icon: '🏆',
          category: BadgeCategory.quiz,
          requiredValue: 50,
          xpReward: 250,
        ),
        Badge(
          id: 'perfect_quiz',
          name: 'Mukemmel!',
          description: 'Bir quizde tum sorulari dogru cevapla',
          icon: '💯',
          category: BadgeCategory.quiz,
          requiredValue: 1,
          xpReward: 50,
        ),

        // Streak badges
        Badge(
          id: 'streak_3',
          name: 'Istikrarli',
          description: '3 gun ust uste calis',
          icon: '🔥',
          category: BadgeCategory.streak,
          requiredValue: 3,
          xpReward: 30,
        ),
        Badge(
          id: 'streak_7',
          name: 'Haftalik Savas',
          description: '7 gun ust uste calis',
          icon: '⚡',
          category: BadgeCategory.streak,
          requiredValue: 7,
          xpReward: 75,
        ),
        Badge(
          id: 'streak_30',
          name: 'Aylik Meydan Okuma',
          description: '30 gun ust uste calis',
          icon: '💪',
          category: BadgeCategory.streak,
          requiredValue: 30,
          xpReward: 300,
        ),

        // Study badges
        Badge(
          id: 'pomodoro_10',
          name: 'Odakli',
          description: '10 Pomodoro seansi tamamla',
          icon: '🍅',
          category: BadgeCategory.study,
          requiredValue: 10,
          xpReward: 50,
        ),
        Badge(
          id: 'study_hour',
          name: 'Bir Saatlik',
          description: '1 saat calisma suresi',
          icon: '⏰',
          category: BadgeCategory.study,
          requiredValue: 60,
          xpReward: 25,
        ),
        Badge(
          id: 'study_10_hours',
          name: 'Maraton Kosucu',
          description: '10 saat calisma suresi',
          icon: '🏃',
          category: BadgeCategory.study,
          requiredValue: 600,
          xpReward: 150,
        ),

        // Level badges
        Badge(
          id: 'level_5',
          name: 'Yukselen Yildiz',
          description: 'Level 5e ulas',
          icon: '⭐',
          category: BadgeCategory.level,
          requiredValue: 5,
          xpReward: 50,
        ),
        Badge(
          id: 'level_10',
          name: 'Deneyimli',
          description: 'Level 10a ulas',
          icon: '🌟',
          category: BadgeCategory.level,
          requiredValue: 10,
          xpReward: 100,
        ),
        Badge(
          id: 'level_25',
          name: 'Usta',
          description: 'Level 25e ulas',
          icon: '👑',
          category: BadgeCategory.level,
          requiredValue: 25,
          xpReward: 250,
        ),
      ];
}
