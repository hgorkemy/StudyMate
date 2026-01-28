// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flashcard.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FlashcardAdapter extends TypeAdapter<Flashcard> {
  @override
  final int typeId = 5;

  @override
  Flashcard read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Flashcard(
      id: fields[0] as String,
      examId: fields[1] as String,
      documentId: fields[2] as String?,
      front: fields[3] as String,
      back: fields[4] as String,
      createdAt: fields[5] as DateTime?,
      difficulty: fields[6] as int,
      timesReviewed: fields[7] as int,
      timesCorrect: fields[8] as int,
      lastReviewedAt: fields[9] as DateTime?,
      nextReviewAt: fields[10] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Flashcard obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.examId)
      ..writeByte(2)
      ..write(obj.documentId)
      ..writeByte(3)
      ..write(obj.front)
      ..writeByte(4)
      ..write(obj.back)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.difficulty)
      ..writeByte(7)
      ..write(obj.timesReviewed)
      ..writeByte(8)
      ..write(obj.timesCorrect)
      ..writeByte(9)
      ..write(obj.lastReviewedAt)
      ..writeByte(10)
      ..write(obj.nextReviewAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlashcardAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
