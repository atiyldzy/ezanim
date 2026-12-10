import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import '../models/city_data.dart';
import '../models/location/coordinates_model.dart';
import '../models/location/location_model.dart';

class LocationService {
  final Box _settingsBox = Hive.box('settingsBox');

  Future<bool> handlePermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('LocationService handlePermission error: $e');
      return false;
    }
  }

  Future<CoordinatesModel?> getCurrentCoordinates() async {
    try {
      final hasPermission = await handlePermission();
      if (!hasPermission) return null;

      Position? position;

      // 1. Try high accuracy live GPS (4s limit)
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 4),
          ),
        );
      } catch (e) {
        debugPrint('High accuracy GPS timeout/fail, checking lastKnown: $e');
      }

      // 2. Fast fallback to last known position (10ms on emulator / indoor)
      if (position == null) {
        try {
          position = await Geolocator.getLastKnownPosition();
        } catch (_) {}
      }

      // 3. Try medium accuracy (network/wifi/cell) if still null
      if (position == null) {
        try {
          position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 3),
            ),
          );
        } catch (_) {}
      }

      if (position != null) {
        return CoordinatesModel(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }
      return null;
    } catch (e) {
      debugPrint('LocationService getCurrentCoordinates error: $e');
      return null;
    }
  }

  Future<LocationModel?> getLocationFromCoordinates(CoordinatesModel coords) async {
    String? resolvedCity;
    String? resolvedDistrict;

    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(
        coords.latitude,
        coords.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        resolvedCity = _cleanProvinceName(place.administrativeArea);
        resolvedDistrict = place.subAdministrativeArea ?? place.locality ?? place.subLocality;
      }
    } catch (e) {
      debugPrint('Reverse geocoding error or offline: $e');
    }

    // If geocoding didn't return a city, calculate the closest Turkish province
    if (resolvedCity == null || resolvedCity.isEmpty) {
      final closest = CityData.findClosestCity(coords.latitude, coords.longitude);
      resolvedCity = closest['city'] as String;
      resolvedDistrict ??= 'Merkez';
    } else {
      // Normalize to 81 Turkish province canonical name if matched
      final matched = CityData.getCoordinatesForCity(resolvedCity);
      resolvedCity = matched['city'] as String? ?? resolvedCity;
      resolvedDistrict ??= 'Merkez';
    }

    final model = LocationModel(
      city: resolvedCity,
      district: resolvedDistrict.trim().isNotEmpty
          ? resolvedDistrict.trim()
          : 'Merkez',
      country: 'Türkiye',
      isAutoLocation: true,
      lastUpdated: DateTime.now(),
      latitude: coords.latitude,
      longitude: coords.longitude,
    );

    await cacheLocation(model);
    return model;
  }

  static String? _cleanProvinceName(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    var clean = raw.trim();
    clean = clean.replaceAll(RegExp(r'\s+ili$', caseSensitive: false), '');
    clean = clean.replaceAll(RegExp(r'\s+valiliği$', caseSensitive: false), '');
    clean = clean.replaceAll(RegExp(r'\s+province$', caseSensitive: false), '');
    return clean.trim();
  }

  Future<LocationModel> selectManualLocation(String city, String district) async {
    final cityCoords = CityData.getCoordinatesForCity(city);
    final lat = (cityCoords['lat'] as num).toDouble();
    final lon = (cityCoords['lon'] as num).toDouble();

    final model = LocationModel(
      city: city,
      district: district,
      country: 'Türkiye',
      isAutoLocation: false,
      lastUpdated: DateTime.now(),
      latitude: lat,
      longitude: lon,
    );
    await cacheLocation(model);
    return model;
  }

  Future<LocationModel?> getLocationFromIp() async {
    try {
      final resp = await http
          .get(Uri.parse('https://ipwho.is/'))
          .timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200) return null;

      final data =
          jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      if (data['success'] == false) return null;

      final lat = (data['latitude'] as num?)?.toDouble();
      final lon = (data['longitude'] as num?)?.toDouble();
      final rawRegion = (data['region'] as String?)?.trim() ?? '';
      final rawCity = (data['city'] as String?)?.trim() ?? '';
      final country = (data['country'] as String?)?.trim() ?? 'Türkiye';

      String resolvedCity = rawRegion.isNotEmpty ? rawRegion : rawCity;
      String resolvedDistrict = rawCity.isNotEmpty ? rawCity : 'Merkez';

      if (lat != null && lon != null && country.toLowerCase().contains('turk')) {
        if (resolvedCity.isNotEmpty) {
          final matched = CityData.getCoordinatesForCity(resolvedCity);
          resolvedCity = matched['city'] as String? ?? resolvedCity;
        } else {
          final closest = CityData.findClosestCity(lat, lon);
          resolvedCity = closest['city'] as String;
        }
      }

      if (resolvedCity.isEmpty) return null;

      final model = LocationModel(
        city: resolvedCity,
        district: resolvedDistrict,
        country: country,
        isAutoLocation: true,
        lastUpdated: DateTime.now(),
        latitude: lat,
        longitude: lon,
      );
      await cacheLocation(model);
      return model;
    } catch (e) {
      debugPrint('LocationService getLocationFromIp error: $e');
      return null;
    }
  }

  Future<void> cacheLocation(LocationModel location) async {
    await _settingsBox.put('cachedLocation', location);
  }

  LocationModel? getCachedLocation() {
    return _settingsBox.get('cachedLocation') as LocationModel?;
  }
}
