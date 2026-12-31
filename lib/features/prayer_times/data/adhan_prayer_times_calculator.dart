import 'package:adhan_dart/adhan_dart.dart' as adhan;

import '../domain/entities/prayer_time.dart';
import '../domain/services/prayer_times_calculator.dart';

class AdhanPrayerTimesCalculator implements PrayerTimesCalculator {
  const AdhanPrayerTimesCalculator();

  @override
  PrayerDay calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required PrayerCalculationMethod method,
  }) {
    final civilDate = DateTime.utc(date.year, date.month, date.day);
    final times = adhan.PrayerTimes(
      date: civilDate,
      coordinates: adhan.Coordinates(latitude, longitude),
      calculationParameters: _parameters(method),
      precision: false,
    );
    return PrayerDay(
      civilDate: civilDate,
      times: {
        PrayerName.fajr: times.fajr.toUtc(),
        PrayerName.sunrise: times.sunrise.toUtc(),
        PrayerName.dhuhr: times.dhuhr.toUtc(),
        PrayerName.asr: times.asr.toUtc(),
        PrayerName.maghrib: times.maghrib.toUtc(),
        PrayerName.isha: times.isha.toUtc(),
      },
    );
  }

  adhan.CalculationParameters _parameters(PrayerCalculationMethod method) {
    return switch (method) {
      PrayerCalculationMethod.tunisia =>
        adhan.CalculationMethodParameters.tunisia(),
      PrayerCalculationMethod.algeria =>
        adhan.CalculationMethodParameters.algerian(),
      PrayerCalculationMethod.morocco =>
        adhan.CalculationMethodParameters.morocco(),
      PrayerCalculationMethod.egypt =>
        adhan.CalculationMethodParameters.egyptian(),
      PrayerCalculationMethod.muslimWorldLeague =>
        adhan.CalculationMethodParameters.muslimWorldLeague(),
      PrayerCalculationMethod.ummAlQura =>
        adhan.CalculationMethodParameters.ummAlQura(),
      PrayerCalculationMethod.turkey =>
        adhan.CalculationMethodParameters.turkiye(),
    };
  }
}
