// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'esma_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EsmaModelAdapter extends TypeAdapter<EsmaModel> {
  @override
  final int typeId = 8;

  @override
  EsmaModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EsmaModel(
      id: fields[0] as int,
      arabic: fields[1] as String,
      turkish: fields[2] as String,
      meaning: fields[3] as String,
      dhikrCount: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, EsmaModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.arabic)
      ..writeByte(2)
      ..write(obj.turkish)
      ..writeByte(3)
      ..write(obj.meaning)
      ..writeByte(4)
      ..write(obj.dhikrCount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EsmaModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
