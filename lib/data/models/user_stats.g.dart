// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_stats.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserStatsAdapter extends TypeAdapter<UserStats> {
  @override
  final int typeId = 7;

  @override
  UserStats read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserStats(
      id: fields[0] as String,
      totalXp: fields[1] as int,
      currentStreak: fields[2] as int,
      longestStreak: fields[3] as int,
      lastActiveDate: fields[4] as DateTime?,
      totalStudyMinutes: fields[5] as int,
      totalQuizzesTaken: fields[6] as int,
      totalQuestionsAnswered: fields[7] as int,
      totalCorrectAnswers: fields[8] as int,
      totalPomodoroSessions: fields[9] as int,
      totalFlashcardsReviewed: fields[10] as int,
      earnedBadgeIds: (fields[11] as List?)?.cast<String>(),
      dailyXpHistory: (fields[12] as Map?)?.cast<String, int>(),
    );
  }

  @override
  void write(BinaryWriter writer, UserStats obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.totalXp)
      ..writeByte(2)
      ..write(obj.currentStreak)
      ..writeByte(3)
      ..write(obj.longestStreak)
      ..writeByte(4)
      ..write(obj.lastActiveDate)
      ..writeByte(5)
      ..write(obj.totalStudyMinutes)
      ..writeByte(6)
      ..write(obj.totalQuizzesTaken)
      ..writeByte(7)
      ..write(obj.totalQuestionsAnswered)
      ..writeByte(8)
      ..write(obj.totalCorrectAnswers)
      ..writeByte(9)
      ..write(obj.totalPomodoroSessions)
      ..writeByte(10)
      ..write(obj.totalFlashcardsReviewed)
      ..writeByte(11)
      ..write(obj.earnedBadgeIds)
      ..writeByte(12)
      ..write(obj.dailyXpHistory);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserStatsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
