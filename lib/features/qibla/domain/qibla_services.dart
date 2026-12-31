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
