// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kaza_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class KazaModelAdapter extends TypeAdapter<KazaModel> {
  @override
  final int typeId = 7;

  @override
  KazaModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return KazaModel(
      namazType: fields[0] as String,
      count: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, KazaModel obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.namazType)
      ..writeByte(1)
      ..write(obj.count);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KazaModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
