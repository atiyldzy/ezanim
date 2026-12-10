import 'package:hive/hive.dart';

part 'reciter_model.g.dart';

@HiveType(typeId: 5)
class ReciterModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String style;

  @HiveField(3)
  String baseUrl;

  ReciterModel({
    required this.id,
    required this.name,
    required this.style,
    required this.baseUrl,
  });
}
