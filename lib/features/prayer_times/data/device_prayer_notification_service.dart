import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/services/prayer_notification_service.dart';
import '../presentation/prayer_time_format.dart';

// shortcut: custom short notification sound is off until a short (<=30s) clip is bundled; enable after adding it.
const bool adhanNotificationSoundAvailable = false;

class DevicePrayerNotificationService implements PrayerNotificationService {
  DevicePrayerNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _adhanChannelId = 'prayer_adhan_v1';
  static const _reminderChannelId = 'prayer_reminder_v1';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _exactAlarmsAllowed = true;

  @override
  bool get exactAlarmsAllowed => _exactAlarmsAllowed;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    ensureTimeZonesInitialized();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_adhan'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      _exactAlarmsAllowed =
          await android?.canScheduleExactNotifications() ?? true;
    }
    _initialized = true;
  }

  @override
  Future<PrayerNotificationPermissions> requestPermissions() async {
    await initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await android?.requestNotificationsPermission() ?? true;
      var exact = await android?.canScheduleExactNotifications() ?? true;
      if (granted && !exact) {
        await android?.requestExactAlarmsPermission();
        exact = await android?.canScheduleExactNotifications() ?? false;
      }
      _exactAlarmsAllowed = exact;
      return PrayerNotificationPermissions(
        notificationsGranted: granted,
        exactAlarmsAllowed: exact,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final granted =
          await ios?.requestPermissions(alert: true, sound: true) ?? true;
      return PrayerNotificationPermissions(
        notificationsGranted: granted,
        exactAlarmsAllowed: true,
      );
    }
    return const PrayerNotificationPermissions(
      notificationsGranted: true,
      exactAlarmsAllowed: true,
    );
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime scheduledAtUtc,
    required String title,
    required String body,
    required bool withAdhanSound,
  }) async {
    await initialize();
    final scheduled = tz.TZDateTime.from(scheduledAtUtc.toUtc(), tz.UTC);
    if (!scheduled.isAfter(tz.TZDateTime.now(tz.UTC))) return;

    final androidDetails = AndroidNotificationDetails(
      withAdhanSound ? _adhanChannelId : _reminderChannelId,
      withAdhanSound ? 'أذان الصلاة' : 'تذكير قبل الصلاة',
      channelDescription: withAdhanSound
          ? 'إشعارات دخول وقت الصلاة'
          : 'تذكير قبل موعد الصلاة بعشر دقائق',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_stat_adhan',
      sound: withAdhanSound && adhanNotificationSoundAvailable
          ? const RawResourceAndroidNotificationSound('adhan_notification')
          : null,
    );
    final darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      sound: withAdhanSound && adhanNotificationSoundAvailable
          ? 'adhan_notification.wav'
          : null,
    );
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      ),
      androidScheduleMode: _exactAlarmsAllowed
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await initialize();
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> cancelAll() async {
    await initialize();
    await _plugin.cancelAllPendingNotifications();
  }
}
