// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shift.dart';

class ShiftAdapter extends TypeAdapter<Shift> {
  @override
  final int typeId = 15;

  @override
  Shift read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Shift(
      id: fields[0] as String,
      staffId: fields[1] as String,
      staffName: fields[2] as String,
      branchId: fields[3] as String,
      openingCash: fields[4] as double,
      startedAt: fields[6] as DateTime,
      closingCash: fields[5] as double?,
      endedAt: fields[7] as DateTime?,
      scheduledStart: fields[8] as DateTime?,
      scheduledEnd: fields[9] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Shift obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.staffId)
      ..writeByte(2)
      ..write(obj.staffName)
      ..writeByte(3)
      ..write(obj.branchId)
      ..writeByte(4)
      ..write(obj.openingCash)
      ..writeByte(5)
      ..write(obj.closingCash)
      ..writeByte(6)
      ..write(obj.startedAt)
      ..writeByte(7)
      ..write(obj.endedAt)
      ..writeByte(8)
      ..write(obj.scheduledStart)
      ..writeByte(9)
      ..write(obj.scheduledEnd);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShiftAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
