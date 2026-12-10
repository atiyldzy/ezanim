import 'package:hive/hive.dart';

part 'ayah_model.g.dart';

@HiveType(typeId: 4)
class AyahModel extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  int surahId;

  @HiveField(2)
  int numberInSurah;

  @HiveField(3)
  String textArabic;

  @HiveField(4)
  String textTurkishMeal;

  @HiveField(5)
  String transliteration;

  @HiveField(6)
  String audioUrl;

  @HiveField(7)
  bool isBookmarked;

  AyahModel({
    required this.id,
    required this.surahId,
    required this.numberInSurah,
    required this.textArabic,
    required this.textTurkishMeal,
    required this.transliteration,
    required this.audioUrl,
    required this.isBookmarked,
  });
}
