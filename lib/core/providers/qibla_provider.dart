import 'package:flutter/material.dart';

class QiblaProvider extends ChangeNotifier {
  double heading = 0.0;
  double qiblaDirection = 155.0; // Default approximate bearing for Turkey to Mecca
  bool isAligned = false;
  bool sensorAvailable = true;

  // Alignment threshold in degrees (±3°)
  static const double _alignmentThreshold = 3.0;

  void updateHeading(double newHeading) {
    if (!newHeading.isNaN && !newHeading.isInfinite) {
      if (heading != newHeading) {
        heading = newHeading;
        _recompute();
      }
    }
  }

  void updateQiblaDirection(double newQibla) {
    if (newQibla > 0 && !newQibla.isNaN && !newQibla.isInfinite) {
      qiblaDirection = newQibla;
      _recompute();
    }
  }

  void updateValues(double newHeading, double newQibla) {
    bool changed = false;
    if (!newHeading.isNaN && !newHeading.isInfinite) {
      heading = newHeading;
      changed = true;
    }
    if (newQibla > 0 && !newQibla.isNaN && !newQibla.isInfinite) {
      qiblaDirection = newQibla;
      changed = true;
    }
    if (changed) _recompute();
  }

  void _recompute() {
    double diff = (heading - qiblaDirection).abs();
    if (diff > 180) diff = 360 - diff;
    isAligned = diff <= _alignmentThreshold;
    notifyListeners();
  }

  void setSensorAvailable(bool available) {
    sensorAvailable = available;
    notifyListeners();
  }

  /// Angular difference between current heading and Qibla
  double get angularDifference {
    double diff = (heading - qiblaDirection).abs();
    if (diff > 180) diff = 360 - diff;
    return diff;
  }

  /// Qibla angle relative to current heading (for rotating arrow)
  double get relativeQiblaAngle {
    return (qiblaDirection - heading + 360) % 360;
  }
}
