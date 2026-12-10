import 'dart:math';

class MosqueModel {
  final String id;
  final String name;
  final double lat;
  final double lon;
  final double distance; // in meters
  final String address;
  final String? city;
  final String? district;

  MosqueModel({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    required this.distance,
    this.address = '',
    this.city,
    this.district,
  });

  String get formattedDistance {
    if (distance < 1000) {
      return '${distance.round()} m';
    } else {
      return '${(distance / 1000).toStringAsFixed(1)} km';
    }
  }

  String get walkingTime {
    // Average walking speed ~ 4.8 km/h = 80 meters per minute
    final minutes = max(1, (distance / 80).round());
    if (minutes < 60) {
      return '~$minutes dk yürüme';
    } else {
      final hours = minutes ~/ 60;
      final remMinutes = minutes % 60;
      return '~$hours sa ${remMinutes > 0 ? '$remMinutes dk' : ''} yürüme';
    }
  }

  String get drivingTime {
    // Average city driving speed ~ 35 km/h = ~583 meters per minute
    final minutes = max(1, (distance / 580).round());
    if (minutes < 60) {
      return '~$minutes dk araç';
    } else {
      final hours = minutes ~/ 60;
      final remMinutes = minutes % 60;
      return '~$hours sa ${remMinutes > 0 ? '$remMinutes dk' : ''} araç';
    }
  }

  factory MosqueModel.fromNominatim(Map<String, dynamic> json, double userLat, double userLon, double dist) {
    final rawName = json['name'] as String?;
    final addressObj = json['address'] as Map<String, dynamic>? ?? {};
    
    final road = addressObj['road'] ?? addressObj['suburb'] ?? addressObj['neighbourhood'] ?? '';
    final district = addressObj['county'] ?? addressObj['town'] ?? addressObj['district'] ?? addressObj['city_district'] ?? '';
    final city = addressObj['province'] ?? addressObj['city'] ?? addressObj['state'] ?? '';

    String finalName = (rawName != null && rawName.trim().isNotEmpty) ? rawName.trim() : '';
    if (finalName.isEmpty) {
      if (road.isNotEmpty) {
        finalName = '$road Camii';
      } else if (district.isNotEmpty) {
        finalName = '$district Camii';
      } else {
        finalName = 'Cami';
      }
    }

    // Build readable concise address
    final addressParts = <String>[];
    if (road.isNotEmpty) addressParts.add(road.toString());
    if (district.isNotEmpty) addressParts.add(district.toString());
    if (city.isNotEmpty) addressParts.add(city.toString());

    return MosqueModel(
      id: json['place_id']?.toString() ?? '${json['lat']}_${json['lon']}',
      name: finalName,
      lat: double.tryParse(json['lat'].toString()) ?? 0.0,
      lon: double.tryParse(json['lon'].toString()) ?? 0.0,
      distance: dist,
      address: addressParts.isNotEmpty ? addressParts.join(', ') : (json['display_name'] ?? ''),
      city: city.isNotEmpty ? city.toString() : null,
      district: district.isNotEmpty ? district.toString() : null,
    );
  }

  factory MosqueModel.fromOverpass(Map<String, dynamic> json, double userLat, double userLon, double dist) {
    final tags = json['tags'] as Map<String, dynamic>? ?? {};
    final rawName = tags['name'] as String?;
    
    double? mLat = json['lat']?.toDouble();
    double? mLon = json['lon']?.toDouble();
    if (mLat == null || mLon == null) {
      if (json['center'] != null) {
        mLat = json['center']['lat']?.toDouble();
        mLon = json['center']['lon']?.toDouble();
      }
    }

    final street = tags['addr:street'] ?? '';
    final suburb = tags['addr:suburb'] ?? '';
    final city = tags['addr:city'] ?? tags['addr:province'] ?? '';

    String finalName = (rawName != null && rawName.trim().isNotEmpty) ? rawName.trim() : '';
    if (finalName.isEmpty) {
      if (street.isNotEmpty) {
        finalName = '$street Camii';
      } else if (suburb.isNotEmpty) {
        finalName = '$suburb Camii';
      } else {
        finalName = 'Cami';
      }
    }

    final addressParts = <String>[];
    if (suburb.isNotEmpty) addressParts.add(suburb.toString());
    if (street.isNotEmpty) addressParts.add(street.toString());
    if (city.isNotEmpty) addressParts.add(city.toString());

    return MosqueModel(
      id: json['id']?.toString() ?? '${mLat}_$mLon',
      name: finalName,
      lat: mLat ?? 0.0,
      lon: mLon ?? 0.0,
      distance: dist,
      address: addressParts.isNotEmpty ? addressParts.join(', ') : 'Türkiye',
      city: city.isNotEmpty ? city.toString() : null,
      district: suburb.isNotEmpty ? suburb.toString() : null,
    );
  }
}
