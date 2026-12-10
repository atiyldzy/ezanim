import 'package:hive/hive.dart';

part 'coordinates_model.g.dart';

@HiveType(typeId: 0)
class CoordinatesModel extends HiveObject {
  @HiveField(0)
  double latitude;

  @HiveField(1)
  double longitude;

  CoordinatesModel({required this.latitude, required this.longitude});
}
