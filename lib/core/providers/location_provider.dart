import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/location/location_model.dart';
import '../models/location/coordinates_model.dart';
import '../services/location_service.dart';

class LocationProvider extends ChangeNotifier {
  final LocationService _locationService = LocationService();

  LocationModel? currentLocation;
  bool isFetchingGPS = false;
  String errorMessage = '';
  late final Future<void> _initFuture;

  /// Optional callback for components that want instant coordinate hooks
  void Function(LocationModel location, CoordinatesModel coords)? onLocationUpdated;

  LocationProvider() {
    _initFuture = _init();
  }

  Future<void> ensureInitialized({
    Duration timeout = const Duration(seconds: 6),
  }) async {
    try {
      await _initFuture.timeout(timeout);
    } catch (_) {}
  }

  Future<void> _init() async {
    currentLocation = _locationService.getCachedLocation();

    // Auto-fetch live GPS on startup if previous mode was auto or first launch
    final isAuto = currentLocation == null || currentLocation!.isAutoLocation;
    if (isAuto) {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        await updateToGPSLocation(silent: true);
      } else {
        currentLocation ??= await _locationService.getLocationFromIp();
        currentLocation ??= LocationModel(
          city: 'İstanbul',
          district: 'Fatih',
          country: 'Türkiye',
          isAutoLocation: true,
          lastUpdated: DateTime.now(),
          latitude: 41.0082,
          longitude: 28.9784,
        );
        notifyListeners();
      }
    } else {
      notifyListeners();
    }
  }

  Future<bool> updateToGPSLocation({bool silent = false}) async {
    isFetchingGPS = true;
    errorMessage = '';
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!silent) {
          // Open settings only if explicitly triggered by the user
          await Geolocator.openLocationSettings();
        }
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          final ipLoc = await _locationService.getLocationFromIp();
          if (ipLoc != null) {
            currentLocation = ipLoc;
            errorMessage = '';
            if (ipLoc.latitude != null && ipLoc.longitude != null) {
              onLocationUpdated?.call(
                ipLoc,
                CoordinatesModel(
                  latitude: ipLoc.latitude!,
                  longitude: ipLoc.longitude!,
                ),
              );
            }
            isFetchingGPS = false;
            notifyListeners();
            return true;
          }
          errorMessage = 'Lütfen cihazınızın konum (GPS) servisini açın.';
          isFetchingGPS = false;
          notifyListeners();
          return false;
        }
      }

      final coords = await _locationService.getCurrentCoordinates();
      if (coords != null) {
        final newLoc = await _locationService.getLocationFromCoordinates(coords);
        if (newLoc != null) {
          currentLocation = newLoc;
          errorMessage = '';
          onLocationUpdated?.call(newLoc, coords);
          isFetchingGPS = false;
          notifyListeners();
          return true;
        } else {
          errorMessage = 'Adres çözümlenemedi.';
        }
      } else {
        final ipLoc = await _locationService.getLocationFromIp();
        if (ipLoc != null) {
          currentLocation = ipLoc;
          errorMessage = '';
          if (ipLoc.latitude != null && ipLoc.longitude != null) {
            onLocationUpdated?.call(
              ipLoc,
              CoordinatesModel(
                latitude: ipLoc.latitude!,
                longitude: ipLoc.longitude!,
              ),
            );
          }
          isFetchingGPS = false;
          notifyListeners();
          return true;
        }
        errorMessage = 'Konum izni reddedildi veya sinyal alınamadı.';
      }
    } catch (e) {
      errorMessage = 'Konum alınamadı: $e';
    } finally {
      currentLocation ??= await _locationService.getLocationFromIp();
      currentLocation ??= LocationModel(
        city: 'İstanbul',
        district: 'Fatih',
        country: 'Türkiye',
        isAutoLocation: true,
        lastUpdated: DateTime.now(),
        latitude: 41.0082,
        longitude: 28.9784,
      );
      isFetchingGPS = false;
      notifyListeners();
    }
    return false;
  }

  Future<void> selectManualCity(String city, String district) async {
    isFetchingGPS = true;
    notifyListeners();

    try {
      final newLoc = await _locationService.selectManualLocation(city, district);
      currentLocation = newLoc;
      errorMessage = '';
      if (newLoc.latitude != null && newLoc.longitude != null) {
        final coords = CoordinatesModel(latitude: newLoc.latitude!, longitude: newLoc.longitude!);
        onLocationUpdated?.call(newLoc, coords);
      }
    } catch (e) {
      errorMessage = 'Şehir seçilemedi: $e';
    } finally {
      isFetchingGPS = false;
      notifyListeners();
    }
  }
}
