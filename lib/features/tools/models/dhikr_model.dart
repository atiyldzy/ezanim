import 'package:hive/hive.dart';

part 'dhikr_model.g.dart';

@HiveType(typeId: 6)
class DhikrModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String arabicText;

  @HiveField(3)
  String meaning;

  @HiveField(4)
  int targetCount;

  @HiveField(5)
  int currentCount;

  @HiveField(6)
  int lapCount;

  DhikrModel({
    required this.id,
    required this.title,
    required this.arabicText,
    required this.meaning,
    required this.targetCount,
    required this.currentCount,
    required this.lapCount,
  });
}
