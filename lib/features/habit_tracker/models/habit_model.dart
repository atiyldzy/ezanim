import 'package:hive/hive.dart';

class HabitModel extends HiveObject {
  String dateStr; // YYYY-MM-DD
  bool imsak;
  bool ogle;
  bool ikindi;
  bool aksam;
  bool yatsi;

  HabitModel({
    required this.dateStr,
    this.imsak = false,
    this.ogle = false,
    this.ikindi = false,
    this.aksam = false,
    this.yatsi = false,
  });

  int get completedCount {
    int count = 0;
    if (imsak) count++;
    if (ogle) count++;
    if (ikindi) count++;
    if (aksam) count++;
    if (yatsi) count++;
    return count;
  }

  bool get isAllCompleted => completedCount == 5;
}

class HabitModelAdapter extends TypeAdapter<HabitModel> {
  @override
  final int typeId = 9;

  @override
  HabitModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HabitModel(
      dateStr: fields[0] as String,
      imsak: fields[1] as bool? ?? false,
      ogle: fields[2] as bool? ?? false,
      ikindi: fields[3] as bool? ?? false,
      aksam: fields[4] as bool? ?? false,
      yatsi: fields[5] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, HabitModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.dateStr)
      ..writeByte(1)
      ..write(obj.imsak)
      ..writeByte(2)
      ..write(obj.ogle)
      ..writeByte(3)
      ..write(obj.ikindi)
      ..writeByte(4)
      ..write(obj.aksam)
      ..writeByte(5)
      ..write(obj.yatsi);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
