import 'package:hive/hive.dart';

part 'prayer_time_model.g.dart';

@HiveType(typeId: 2)
class PrayerTimeModel extends HiveObject {
  @HiveField(0)
  DateTime imsak;

  @HiveField(1)
  DateTime fajr;

  @HiveField(2)
  DateTime sunrise;

  @HiveField(3)
  DateTime dhuhr;

  @HiveField(4)
  DateTime asr;

  @HiveField(5)
  DateTime maghrib;

  @HiveField(6)
  DateTime isha;

  @HiveField(7)
  DateTime date;

  @HiveField(8)
  String calculationMethod;

  PrayerTimeModel({
    required this.imsak,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.date,
    required this.calculationMethod,
  });

  DateTime? timeForPrayer(String slot) {
    switch (slot.toLowerCase()) {
      case 'imsak': return imsak;
      case 'fajr': return fajr;
      case 'sunrise': return sunrise;
      case 'dhuhr': return dhuhr;
      case 'asr': return asr;
      case 'maghrib': return maghrib;
      case 'isha': return isha;
      default: return null;
    }
  }
}
