// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_credentials.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AdminCredentialsAdapter extends TypeAdapter<AdminCredentials> {
  @override
  final int typeId = 7;

  @override
  AdminCredentials read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AdminCredentials(
      pinHash: fields[0] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AdminCredentials obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.pinHash);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminCredentialsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
