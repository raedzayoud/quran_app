enum PrayerName {
  fajr('الفجر'),
  sunrise('الشروق'),
  dhuhr('الظهر'),
  asr('العصر'),
  maghrib('المغرب'),
  isha('العشاء');

  const PrayerName(this.arabicLabel);

  final String arabicLabel;

  bool get isObligatory => this != sunrise;

  static Iterable<PrayerName> get obligatory =>
      values.where((prayer) => prayer.isObligatory);
}

enum PrayerCalculationMethod {
  tunisia('تونس'),
  algeria('الجزائر'),
  morocco('المغرب'),
  egypt('مصر'),
  muslimWorldLeague('رابطة العالم الإسلامي'),
  ummAlQura('أم القرى'),
  turkey('تركيا');

  const PrayerCalculationMethod(this.arabicLabel);

  final String arabicLabel;
}

enum PrayerLocationMode { manual, automatic }

class PrayerCity {
  const PrayerCity({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
}

class PrayerDay {
  const PrayerDay({required this.civilDate, required this.times});

  final DateTime civilDate;
  final Map<PrayerName, DateTime> times;

  DateTime timeOf(PrayerName name) => times[name]!;
}

class PrayerMoment {
  const PrayerMoment({required this.name, required this.time});

  final PrayerName name;
  final DateTime time;
}

class PrayerStatus {
  const PrayerStatus({
    required this.currentPrayer,
    required this.nextPrayer,
    required this.nextPrayerTime,
  });

  final PrayerName currentPrayer;
  final PrayerName nextPrayer;
  final DateTime nextPrayerTime;
}

PrayerStatus resolvePrayerStatus({
  required DateTime now,
  required PrayerDay today,
  required PrayerDay tomorrow,
}) {
  PrayerName? previous;
  for (final name in PrayerName.obligatory) {
    final time = today.timeOf(name);
    if (time.isAfter(now)) {
      return PrayerStatus(
        currentPrayer: previous ?? PrayerName.isha,
        nextPrayer: name,
        nextPrayerTime: time,
      );
    }
    previous = name;
  }
  return PrayerStatus(
    currentPrayer: PrayerName.isha,
    nextPrayer: PrayerName.fajr,
    nextPrayerTime: tomorrow.timeOf(PrayerName.fajr),
  );
}
