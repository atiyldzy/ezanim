// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_time_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PrayerTimeModelAdapter extends TypeAdapter<PrayerTimeModel> {
  @override
  final int typeId = 2;

  @override
  PrayerTimeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PrayerTimeModel(
      imsak: fields[0] as DateTime,
      fajr: fields[1] as DateTime,
      sunrise: fields[2] as DateTime,
      dhuhr: fields[3] as DateTime,
      asr: fields[4] as DateTime,
      maghrib: fields[5] as DateTime,
      isha: fields[6] as DateTime,
      date: fields[7] as DateTime,
      calculationMethod: fields[8] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PrayerTimeModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.imsak)
      ..writeByte(1)
      ..write(obj.fajr)
      ..writeByte(2)
      ..write(obj.sunrise)
      ..writeByte(3)
      ..write(obj.dhuhr)
      ..writeByte(4)
      ..write(obj.asr)
      ..writeByte(5)
      ..write(obj.maghrib)
      ..writeByte(6)
      ..write(obj.isha)
      ..writeByte(7)
      ..write(obj.date)
      ..writeByte(8)
      ..write(obj.calculationMethod);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PrayerTimeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
