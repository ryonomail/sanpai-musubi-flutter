// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visit_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class VisitRecordAdapter extends TypeAdapter<VisitRecord> {
  @override
  final int typeId = 0;

  @override
  VisitRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return VisitRecord()
      ..id = fields[0] as String
      ..shrineName = fields[1] as String
      ..location = fields[2] as String?
      ..date = fields[3] as DateTime
      ..purpose = fields[4] as String
      ..mood = fields[5] as int
      ..rokuyo = fields[6] as String
      ..sekkiName = fields[7] as String
      ..photoPaths = (fields[8] as List).cast<String>()
      ..createdAt = fields[9] as DateTime
      ..latitude = fields[10] as double?
      ..longitude = fields[11] as double?
      ..result = fields[12] as String?;
  }

  @override
  void write(BinaryWriter writer, VisitRecord obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.shrineName)
      ..writeByte(2)
      ..write(obj.location)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.purpose)
      ..writeByte(5)
      ..write(obj.mood)
      ..writeByte(6)
      ..write(obj.rokuyo)
      ..writeByte(7)
      ..write(obj.sekkiName)
      ..writeByte(8)
      ..write(obj.photoPaths)
      ..writeByte(9)
      ..write(obj.createdAt)
      ..writeByte(10)
      ..write(obj.latitude)
      ..writeByte(11)
      ..write(obj.longitude)
      ..writeByte(12)
      ..write(obj.result);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisitRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
