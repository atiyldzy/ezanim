import 'package:hive/hive.dart';

part 'location_model.g.dart';

@HiveType(typeId: 1)
class LocationModel extends HiveObject {
  @HiveField(0)
  String city;

  @HiveField(1)
  String district;

  @HiveField(2)
  String country;

  @HiveField(3)
  bool isAutoLocation;

  @HiveField(4)
  DateTime lastUpdated;

  @HiveField(5)
  double? latitude;

  @HiveField(6)
  double? longitude;

  LocationModel({
    required this.city,
    required this.district,
    required this.country,
    required this.isAutoLocation,
    required this.lastUpdated,
    this.latitude,
    this.longitude,
  });
}
