class PrayerNotificationPermissions {
  const PrayerNotificationPermissions({
    required this.notificationsGranted,
    required this.exactAlarmsAllowed,
  });

  final bool notificationsGranted;
  final bool exactAlarmsAllowed;
}

abstract interface class PrayerNotificationService {
  bool get exactAlarmsAllowed;

  Future<void> initialize();

  Future<PrayerNotificationPermissions> requestPermissions();

  Future<void> schedule({
    required int id,
    required DateTime scheduledAtUtc,
    required String title,
    required String body,
    required bool withAdhanSound,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();
}
