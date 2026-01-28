// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exam.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ExamAdapter extends TypeAdapter<Exam> {
  @override
  final int typeId = 1;

  @override
  Exam read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Exam(
      id: fields[0] as String,
      periodId: fields[1] as String,
      subject: fields[2] as String,
      examDate: fields[3] as DateTime,
      documentIds: (fields[4] as List?)?.cast<String>(),
      quizIds: (fields[5] as List?)?.cast<String>(),
      flashcardIds: (fields[6] as List?)?.cast<String>(),
      progress: fields[7] as double,
      priority: fields[8] as int,
      createdAt: fields[9] as DateTime?,
      updatedAt: fields[10] as DateTime?,
      colorIndex: fields[11] as int,
      notes: fields[12] as String?,
      totalStudyMinutes: fields[13] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Exam obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.periodId)
      ..writeByte(2)
      ..write(obj.subject)
      ..writeByte(3)
      ..write(obj.examDate)
      ..writeByte(4)
      ..write(obj.documentIds)
      ..writeByte(5)
      ..write(obj.quizIds)
      ..writeByte(6)
      ..write(obj.flashcardIds)
      ..writeByte(7)
      ..write(obj.progress)
      ..writeByte(8)
      ..write(obj.priority)
      ..writeByte(9)
      ..write(obj.createdAt)
      ..writeByte(10)
      ..write(obj.updatedAt)
      ..writeByte(11)
      ..write(obj.colorIndex)
      ..writeByte(12)
      ..write(obj.notes)
      ..writeByte(13)
      ..write(obj.totalStudyMinutes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExamAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
