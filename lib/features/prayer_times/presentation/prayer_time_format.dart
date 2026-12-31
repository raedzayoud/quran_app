import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

bool _timeZonesInitialized = false;

void ensureTimeZonesInitialized() {
  if (_timeZonesInitialized) return;
  tz_data.initializeTimeZones();
  _timeZonesInitialized = true;
}

tz.Location tunisLocation() {
  ensureTimeZonesInitialized();
  return tz.getLocation('Africa/Tunis');
}

DateTime prayerCivilDate(DateTime instant, {required bool tunisiaTime}) {
  final local = tunisiaTime
      ? tz.TZDateTime.from(instant, tunisLocation())
      : instant.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}

String formatPrayerTime(DateTime instant, {required bool tunisiaTime}) {
  final local = tunisiaTime
      ? tz.TZDateTime.from(instant, tunisLocation())
      : instant.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final period = local.hour < 12 ? 'ص' : 'م';
  return '${_twoDigits(hour)}:${_twoDigits(local.minute)} $period';
}

String formatPrayerCountdown(Duration remaining) {
  final safe = remaining.isNegative ? Duration.zero : remaining;
  final hours = safe.inHours;
  final minutes = safe.inMinutes.remainder(60);
  final seconds = safe.inSeconds.remainder(60);
  return '${_twoDigits(hours)}:${_twoDigits(minutes)}:${_twoDigits(seconds)}';
}

String _twoDigits(int value) {
  return value.toString().padLeft(2, '0');
}
