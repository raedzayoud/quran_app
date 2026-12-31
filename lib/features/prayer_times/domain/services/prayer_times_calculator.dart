import '../entities/prayer_time.dart';

abstract interface class PrayerTimesCalculator {
  PrayerDay calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required PrayerCalculationMethod method,
  });
}
