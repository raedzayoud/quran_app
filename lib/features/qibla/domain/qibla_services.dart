class QiblaLocation {
  const QiblaLocation({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

enum QiblaLocationFailure {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unavailable,
}

class QiblaLocationException implements Exception {
  const QiblaLocationException(this.failure);

  final QiblaLocationFailure failure;

  @override
  String toString() => 'QiblaLocationException($failure)';
}

abstract interface class QiblaLocationService {
  Future<QiblaLocation> loadLocation();

  Future<void> openAppSettings();

  Future<void> openLocationSettings();
}

class QiblaCompassReading {
  const QiblaCompassReading({
    required this.heading,
    required this.needsCalibration,
    this.accuracy,
  });

  final double? heading;
  final bool needsCalibration;
  final double? accuracy;
}

abstract interface class QiblaCompassService {
  bool get headingIsTrueNorth;

  Future<bool> isAvailable();

  Stream<QiblaCompassReading> get readings;
}
