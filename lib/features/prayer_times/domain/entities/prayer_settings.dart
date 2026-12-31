import 'prayer_time.dart';

class PrayerSettings {
  const PrayerSettings({
    this.locationMode = PrayerLocationMode.manual,
    this.cityId = 'tunis',
    this.locationLabel = 'تونس',
    this.latitude = 36.8065,
    this.longitude = 10.1815,
    this.method = PrayerCalculationMethod.tunisia,
    this.notificationsEnabled = false,
    this.fajrNotification = true,
    this.dhuhrNotification = true,
    this.asrNotification = true,
    this.maghribNotification = true,
    this.ishaNotification = true,
    this.prePrayerReminderEnabled = false,
  });

  final PrayerLocationMode locationMode;
  final String cityId;
  final String locationLabel;
  final double latitude;
  final double longitude;
  final PrayerCalculationMethod method;
  final bool notificationsEnabled;
  final bool fajrNotification;
  final bool dhuhrNotification;
  final bool asrNotification;
  final bool maghribNotification;
  final bool ishaNotification;
  final bool prePrayerReminderEnabled;

  bool isNotificationEnabled(PrayerName prayer) {
    return switch (prayer) {
      PrayerName.fajr => fajrNotification,
      PrayerName.dhuhr => dhuhrNotification,
      PrayerName.asr => asrNotification,
      PrayerName.maghrib => maghribNotification,
      PrayerName.isha => ishaNotification,
      PrayerName.sunrise => false,
    };
  }

  PrayerSettings copyWith({
    PrayerLocationMode? locationMode,
    String? cityId,
    String? locationLabel,
    double? latitude,
    double? longitude,
    PrayerCalculationMethod? method,
    bool? notificationsEnabled,
    bool? fajrNotification,
    bool? dhuhrNotification,
    bool? asrNotification,
    bool? maghribNotification,
    bool? ishaNotification,
    bool? prePrayerReminderEnabled,
  }) {
    return PrayerSettings(
      locationMode: locationMode ?? this.locationMode,
      cityId: cityId ?? this.cityId,
      locationLabel: locationLabel ?? this.locationLabel,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      method: method ?? this.method,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      fajrNotification: fajrNotification ?? this.fajrNotification,
      dhuhrNotification: dhuhrNotification ?? this.dhuhrNotification,
      asrNotification: asrNotification ?? this.asrNotification,
      maghribNotification: maghribNotification ?? this.maghribNotification,
      ishaNotification: ishaNotification ?? this.ishaNotification,
      prePrayerReminderEnabled:
          prePrayerReminderEnabled ?? this.prePrayerReminderEnabled,
    );
  }

  PrayerSettings withPrayerNotification(PrayerName prayer, bool enabled) {
    return switch (prayer) {
      PrayerName.fajr => copyWith(fajrNotification: enabled),
      PrayerName.dhuhr => copyWith(dhuhrNotification: enabled),
      PrayerName.asr => copyWith(asrNotification: enabled),
      PrayerName.maghrib => copyWith(maghribNotification: enabled),
      PrayerName.isha => copyWith(ishaNotification: enabled),
      PrayerName.sunrise => this,
    };
  }

  @override
  bool operator ==(Object other) {
    return other is PrayerSettings &&
        other.locationMode == locationMode &&
        other.cityId == cityId &&
        other.locationLabel == locationLabel &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.method == method &&
        other.notificationsEnabled == notificationsEnabled &&
        other.fajrNotification == fajrNotification &&
        other.dhuhrNotification == dhuhrNotification &&
        other.asrNotification == asrNotification &&
        other.maghribNotification == maghribNotification &&
        other.ishaNotification == ishaNotification &&
        other.prePrayerReminderEnabled == prePrayerReminderEnabled;
  }

  @override
  int get hashCode => Object.hash(
    locationMode,
    cityId,
    locationLabel,
    latitude,
    longitude,
    method,
    notificationsEnabled,
    fajrNotification,
    dhuhrNotification,
    asrNotification,
    maghribNotification,
    ishaNotification,
    prePrayerReminderEnabled,
  );
}
