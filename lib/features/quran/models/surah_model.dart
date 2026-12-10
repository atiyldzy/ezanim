import 'package:hive/hive.dart';

part 'surah_model.g.dart';

@HiveType(typeId: 3)
class SurahModel extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String nameArabic;

  @HiveField(2)
  String nameTurkish;

  @HiveField(3)
  String nameEnglish;

  @HiveField(4)
  int totalAyahs;

  @HiveField(5)
  String revelationType;

  @HiveField(6)
  int pageNumber;

  @HiveField(7)
  int juzNumber;

  SurahModel({
    required this.id,
    required this.nameArabic,
    required this.nameTurkish,
    required this.nameEnglish,
    required this.totalAyahs,
    required this.revelationType,
    required this.pageNumber,
    required this.juzNumber,
  });
}
