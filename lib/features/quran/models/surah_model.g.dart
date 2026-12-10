// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'surah_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SurahModelAdapter extends TypeAdapter<SurahModel> {
  @override
  final int typeId = 3;

  @override
  SurahModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SurahModel(
      id: fields[0] as int,
      nameArabic: fields[1] as String,
      nameTurkish: fields[2] as String,
      nameEnglish: fields[3] as String,
      totalAyahs: fields[4] as int,
      revelationType: fields[5] as String,
      pageNumber: fields[6] as int,
      juzNumber: fields[7] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SurahModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nameArabic)
      ..writeByte(2)
      ..write(obj.nameTurkish)
      ..writeByte(3)
      ..write(obj.nameEnglish)
      ..writeByte(4)
      ..write(obj.totalAyahs)
      ..writeByte(5)
      ..write(obj.revelationType)
      ..writeByte(6)
      ..write(obj.pageNumber)
      ..writeByte(7)
      ..write(obj.juzNumber);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SurahModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
