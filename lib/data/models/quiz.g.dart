// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class QuizAdapter extends TypeAdapter<Quiz> {
  @override
  final int typeId = 3;

  @override
  Quiz read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Quiz(
      id: fields[0] as String,
      examId: fields[1] as String,
      documentId: fields[2] as String?,
      title: fields[3] as String,
      questions: (fields[4] as List).cast<Question>(),
      createdAt: fields[5] as DateTime?,
      lastScore: fields[6] as int?,
      lastAttemptDate: fields[7] as DateTime?,
      attemptCount: fields[8] as int,
      bestScore: fields[9] as int?,
      totalTimeSeconds: fields[10] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, Quiz obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.examId)
      ..writeByte(2)
      ..write(obj.documentId)
      ..writeByte(3)
      ..write(obj.title)
      ..writeByte(4)
      ..write(obj.questions)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.lastScore)
      ..writeByte(7)
      ..write(obj.lastAttemptDate)
      ..writeByte(8)
      ..write(obj.attemptCount)
      ..writeByte(9)
      ..write(obj.bestScore)
      ..writeByte(10)
      ..write(obj.totalTimeSeconds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
