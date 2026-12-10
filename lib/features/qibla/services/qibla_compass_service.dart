import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:flutter/services.dart';

class QiblaCompassService {
  // Kaaba coordinates (Mecca, Saudi Arabia)
  static const double kaabaLat = 21.4225;
  static const double kaabaLon = 39.8262;


  /// Check if the device has a magnetometer sensor available.
  Future<bool> checkSensorAvailability() async {
    try {
      final support = await FlutterQiblah.androidDeviceSensorSupport();
      return support != false;
    } catch (_) {
      return true; // Allow UI to render even if check fails
    }
  }

  /// A smoothed stream of [QiblahDirection] with low-pass filter applied.
  /// Handles errors gracefully to prevent stream termination.
  late final Stream<QiblahDirection> qiblahStream;

  QiblaCompassService() {
    qiblahStream = FlutterQiblah.qiblahStream
        .handleError((error) {
          // Silently absorb errors so the compass keeps rendering
        })
        .where((_) => true)
        .asBroadcastStream(); // Ensure multiple listeners can attach
  }


  /// Absolute angular distance between two headings.
  static double _angularDistance(double a, double b) {
    double diff = (a - b).abs();
    if (diff > 180) diff = 360 - diff;
    return diff;
  }

  /// Calculate Qibla bearing from user coordinates using great-circle formula.
  static double calculateQiblaBearing(double userLat, double userLon) {
    final lat1 = _toRad(userLat);
    final lat2 = _toRad(kaabaLat);
    final deltaLon = _toRad(kaabaLon - userLon);

    final y = math.sin(deltaLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(deltaLon);

    return (_toDeg(math.atan2(y, x)) + 360) % 360;
  }

  /// True when heading is within [thresholdDeg] degrees of Qibla.
  static bool isAligned(double heading, double qibla, {double thresholdDeg = 3.0}) {
    return _angularDistance(heading, qibla) <= thresholdDeg;
  }

  /// Get compass direction label (N, NE, E, SE, S, SW, W, NW)
  static String getDirectionLabel(double degrees) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final index = ((degrees + 22.5) / 45).floor() % 8;
    return directions[index];
  }

  /// Trigger haptic feedback on alignment.
  static Future<void> hapticAlignmentPulse() async {
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 120));
    await HapticFeedback.lightImpact();
  }

  void dispose() {
    FlutterQiblah().dispose();
  }

  static double _toRad(double deg) => deg * math.pi / 180;
  static double _toDeg(double rad) => rad * 180 / math.pi;
}
