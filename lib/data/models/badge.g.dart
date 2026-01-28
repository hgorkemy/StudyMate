// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badge.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BadgeAdapter extends TypeAdapter<Badge> {
  @override
  final int typeId = 8;

  @override
  Badge read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Badge(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String,
      icon: fields[3] as String,
      category: fields[4] as BadgeCategory,
      requiredValue: fields[5] as int,
      isEarned: fields[6] as bool,
      earnedAt: fields[7] as DateTime?,
      xpReward: fields[8] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Badge obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.icon)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.requiredValue)
      ..writeByte(6)
      ..write(obj.isEarned)
      ..writeByte(7)
      ..write(obj.earnedAt)
      ..writeByte(8)
      ..write(obj.xpReward);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BadgeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BadgeCategoryAdapter extends TypeAdapter<BadgeCategory> {
  @override
  final int typeId = 10;

  @override
  BadgeCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return BadgeCategory.quiz;
      case 1:
        return BadgeCategory.streak;
      case 2:
        return BadgeCategory.study;
      case 3:
        return BadgeCategory.level;
      case 4:
        return BadgeCategory.special;
      default:
        return BadgeCategory.quiz;
    }
  }

  @override
  void write(BinaryWriter writer, BadgeCategory obj) {
    switch (obj) {
      case BadgeCategory.quiz:
        writer.writeByte(0);
        break;
      case BadgeCategory.streak:
        writer.writeByte(1);
        break;
      case BadgeCategory.study:
        writer.writeByte(2);
        break;
      case BadgeCategory.level:
        writer.writeByte(3);
        break;
      case BadgeCategory.special:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BadgeCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
