// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'orders.dart';

class OrdersAdapter extends TypeAdapter<Orders> {
  @override
  final int typeId = 0;

  @override
  Orders read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Orders(
      id: fields[0] as String,
      total: fields[1] as double,
      createdAt: fields[2] as DateTime,
      items: (fields[3] as List).cast<OrderItem>(),
      branchId: fields[4] as String,
      status: fields[5] as OrderStatus,
      tableId: fields[6] as String?,
      billedByStaffId: fields[7] as String?,
      billedByName: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Orders obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.total)
      ..writeByte(2)
      ..write(obj.createdAt)
      ..writeByte(3)
      ..write(obj.items)
      ..writeByte(4)
      ..write(obj.branchId)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.tableId)
      ..writeByte(7)
      ..write(obj.billedByStaffId)
      ..writeByte(8)
      ..write(obj.billedByName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrdersAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
