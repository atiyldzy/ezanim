import 'package:hive/hive.dart';

part 'esma_model.g.dart';

@HiveType(typeId: 8)
class EsmaModel extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String arabic;

  @HiveField(2)
  String turkish;

  @HiveField(3)
  String meaning;

  @HiveField(4)
  int dhikrCount;

  EsmaModel({
    required this.id,
    required this.arabic,
    required this.turkish,
    required this.meaning,
    required this.dhikrCount,
  });
}
