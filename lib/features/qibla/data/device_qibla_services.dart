import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_compass_plus/flutter_compass_plus.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/qibla_services.dart';

class GeolocatorQiblaLocationService implements QiblaLocationService {
  const GeolocatorQiblaLocationService();

  @override
  Future<QiblaLocation> loadLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw const QiblaLocationException(
          QiblaLocationFailure.serviceDisabled,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw const QiblaLocationException(
          QiblaLocationFailure.permissionDenied,
        );
      }
      if (permission == LocationPermission.deniedForever) {
        throw const QiblaLocationException(
          QiblaLocationFailure.permissionDeniedForever,
        );
      }
      if (permission == LocationPermission.unableToDetermine) {
        throw const QiblaLocationException(QiblaLocationFailure.unavailable);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return QiblaLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on QiblaLocationException {
      rethrow;
    } on TimeoutException {
      throw const QiblaLocationException(QiblaLocationFailure.unavailable);
    } catch (_) {
      throw const QiblaLocationException(QiblaLocationFailure.unavailable);
    }
  }

  @override
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  @override
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }
}

class FlutterQiblaCompassService implements QiblaCompassService {
  const FlutterQiblaCompassService();

  @override
  bool get headingIsTrueNorth => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<bool> isAvailable() async {
    try {
      if (!await FlutterCompass.isAvailable()) return false;
    } catch (_) {
      return false;
    }
    try {
      await FlutterCompass.setUpdateInterval(const Duration(milliseconds: 80));
    } catch (_) {
      // The update interval is optional; the default sensor rate still works.
    }
    return true;
  }

  @override
  Stream<QiblaCompassReading> get readings {
    final events = FlutterCompass.events;
    if (events == null) return const Stream.empty();
    return events.map(
      (event) => QiblaCompassReading(
        heading: event.heading,
        needsCalibration: event.needsCalibration,
        accuracy: event.accuracy,
      ),
    );
  }
}
