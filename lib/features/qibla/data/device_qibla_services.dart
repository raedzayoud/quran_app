import 'package:flutter/foundation.dart';
import 'package:flutter_compass_plus/flutter_compass_plus.dart';

import '../domain/qibla_services.dart';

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
