import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/location/device_location_service.dart';
import '../data/adhan_prayer_times_calculator.dart';
import '../data/device_prayer_notification_service.dart';
import '../data/just_audio_adhan_player.dart';
import '../data/tunisia_cities.dart';
import '../domain/entities/prayer_settings.dart';
import '../domain/entities/prayer_time.dart';
import '../domain/repositories/prayer_settings_repository.dart';
import '../domain/services/adhan_audio_player.dart';
import '../domain/services/prayer_notification_service.dart';
import '../domain/services/prayer_times_calculator.dart';
import 'prayer_time_format.dart';

int prayerNotificationId(
  DateTime civilDate,
  PrayerName prayer, {
  bool reminder = false,
}) {
  final date = DateTime.utc(civilDate.year, civilDate.month, civilDate.day);
  final days = date.difference(DateTime.utc(2000)).inDays;
  return days * 100 + prayer.index * 2 + (reminder ? 1 : 0);
}

class PrayerTimesController extends ChangeNotifier {
  PrayerTimesController({
    required PrayerSettingsRepository settingsRepository,
    required PrayerTimesCalculator calculator,
    required DeviceLocationService locationService,
    required PrayerNotificationService notificationService,
    required AdhanAudioPlayer audioPlayer,
    DateTime Function()? now,
    bool startTicker = true,
    Duration tickInterval = const Duration(seconds: 1),
  }) : _settingsRepository = settingsRepository,
       _calculator = calculator,
       _locationService = locationService,
       _notificationService = notificationService,
       _audioPlayer = audioPlayer,
       _now = now ?? DateTime.now,
       _startTicker = startTicker,
       _tickInterval = tickInterval;

  factory PrayerTimesController.device({
    required PrayerSettingsRepository settingsRepository,
    DateTime Function()? now,
    bool startTicker = true,
  }) {
    return PrayerTimesController(
      settingsRepository: settingsRepository,
      calculator: const AdhanPrayerTimesCalculator(),
      locationService: const GeolocatorDeviceLocationService(),
      notificationService: DevicePrayerNotificationService(),
      audioPlayer: JustAudioAdhanPlayer(),
      now: now,
      startTicker: startTicker,
    );
  }

  final PrayerSettingsRepository _settingsRepository;
  final PrayerTimesCalculator _calculator;
  final DeviceLocationService _locationService;
  final PrayerNotificationService _notificationService;
  final AdhanAudioPlayer _audioPlayer;
  final DateTime Function() _now;
  final bool _startTicker;
  final Duration _tickInterval;

  PrayerSettings _settings = const PrayerSettings();
  PrayerDay? _today;
  PrayerDay? _tomorrow;
  PrayerStatus? _status;
  Duration _remaining = Duration.zero;
  bool _initialized = false;
  bool _loading = true;
  bool _appForeground = true;
  bool _audioAvailable = false;
  bool _disposed = false;
  String? _notice;
  String? _loadError;
  Timer? _timer;
  Future<void> _notificationQueue = Future<void>.value();
  final Set<DateTime> _triggeredPrayerTimes = {};
  final Set<int> _suppressedNotificationIds = {};

  PrayerSettings get settings => _settings;
  PrayerDay? get today => _today;
  PrayerDay? get tomorrow => _tomorrow;
  PrayerStatus? get status => _status;
  Duration get remaining => _remaining;
  bool get loading => _loading;
  bool get initialized => _initialized;
  bool get usesTunisiaTime =>
      _settings.locationMode == PrayerLocationMode.manual;
  bool get exactAlarmsAllowed => _notificationService.exactAlarmsAllowed;
  String? get notice => _notice;
  String? get loadError => _loadError;

  bool isNotificationEnabledFor(PrayerName prayer) {
    return _settings.notificationsEnabled &&
        _settings.isNotificationEnabled(prayer);
  }

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      _settings = await _settingsRepository.load();
    } catch (_) {
      _notice = 'تعذر تحميل إعدادات الصلاة. تم استخدام الإعدادات الافتراضية.';
    }
    try {
      _audioAvailable = await _audioPlayer.isAvailable();
    } catch (_) {
      _audioAvailable = false;
    }
    if (_disposed) return;
    _recalculate();
    _loading = false;
    _initialized = true;
    _notify();
    if (_startTicker) {
      _timer = Timer.periodic(_tickInterval, (_) => tick());
    }
    try {
      await _notificationService.initialize();
    } catch (_) {
      // Scheduling below reports the failure in the UI.
    }
    await _rescheduleNotifications();
  }

  Future<void> retry() async {
    _recalculate();
    _notify();
    await _rescheduleNotifications();
  }

  void tick() {
    if (!_initialized || _disposed) return;
    final current = _now().toUtc();
    final civil = prayerCivilDate(current, tunisiaTime: usesTunisiaTime);
    final previous = _status;
    final dateChanged = _today == null || _today!.civilDate != civil;
    if (dateChanged) {
      _recalculate(now: current);
      unawaited(_rescheduleNotifications());
    }
    if (_today != null && _tomorrow != null) {
      _status = resolvePrayerStatus(
        now: current,
        today: _today!,
        tomorrow: _tomorrow!,
      );
      _remaining = _status!.nextPrayerTime.difference(current);
    }
    _handlePrayerTransition(previous, current);
    _notify();
  }

  void _handlePrayerTransition(PrayerStatus? previous, DateTime current) {
    if (previous == null) return;
    final due = previous.nextPrayerTime.toUtc();
    final prayer = previous.nextPrayer;
    if (!isNotificationEnabledFor(prayer) || !_audioAvailable) return;
    final id = prayerNotificationId(
      prayerCivilDate(due, tunisiaTime: usesTunisiaTime),
      prayer,
    );
    final untilDue = due.difference(current);
    if (_appForeground &&
        !untilDue.isNegative &&
        untilDue <= const Duration(seconds: 2)) {
      if (_suppressedNotificationIds.add(id)) {
        unawaited(_notificationService.cancel(id).catchError((_) {}));
      }
    }
    final sinceDue = current.difference(due);
    if (_appForeground &&
        !sinceDue.isNegative &&
        sinceDue <= const Duration(seconds: 10) &&
        !_triggeredPrayerTimes.contains(due)) {
      _triggeredPrayerTimes.add(due);
      unawaited(_audioPlayer.play(fajr: prayer == PrayerName.fajr));
    }
  }

  void _recalculate({DateTime? now}) {
    final current = (now ?? _now()).toUtc();
    final civil = prayerCivilDate(current, tunisiaTime: usesTunisiaTime);
    final tomorrowCivil = DateTime.utc(civil.year, civil.month, civil.day + 1);
    try {
      _today = _calculator.calculate(
        date: civil,
        latitude: _settings.latitude,
        longitude: _settings.longitude,
        method: _settings.method,
      );
      _tomorrow = _calculator.calculate(
        date: tomorrowCivil,
        latitude: _settings.latitude,
        longitude: _settings.longitude,
        method: _settings.method,
      );
      _status = resolvePrayerStatus(
        now: current,
        today: _today!,
        tomorrow: _tomorrow!,
      );
      _remaining = _status!.nextPrayerTime.difference(current);
      _loadError = null;
    } catch (_) {
      _today = null;
      _tomorrow = null;
      _status = null;
      _remaining = Duration.zero;
      _loadError = 'تعذر حساب مواقيت الصلاة.';
    }
  }

  Future<bool> setMethod(PrayerCalculationMethod method) {
    return _applySettings(_settings.copyWith(method: method));
  }

  Future<bool> selectCity(PrayerCity city) {
    return _applySettings(settingsForCity(_settings, city));
  }

  Future<LocationFailure?> useCurrentLocation() async {
    try {
      final location = await _locationService.loadLocation();
      if (_disposed) return null;
      final updated = _settings.copyWith(
        locationMode: PrayerLocationMode.automatic,
        locationLabel: 'موقعي الحالي',
        latitude: location.latitude,
        longitude: location.longitude,
      );
      await _applySettings(updated);
      return null;
    } on DeviceLocationException catch (error) {
      return error.failure;
    } catch (_) {
      return LocationFailure.unavailable;
    }
  }

  Future<void> openAppSettings() async {
    try {
      await _locationService.openAppSettings();
    } catch (_) {
      // The platform settings screen may not be available.
    }
  }

  Future<void> openLocationSettings() async {
    try {
      await _locationService.openLocationSettings();
    } catch (_) {
      // The platform location settings screen may not be available.
    }
  }

  Future<bool> setNotificationsEnabled(bool enabled) async {
    if (!enabled) {
      unawaited(_audioPlayer.stop());
      return _applySettings(_settings.copyWith(notificationsEnabled: false));
    }
    if (_settings.notificationsEnabled) return true;
    try {
      final permissions = await _notificationService.requestPermissions();
      if (!permissions.notificationsGranted) {
        _notice = 'لم يُسمح بالإشعارات. يمكنك تفعيلها من إعدادات الجهاز.';
        _notify();
        return false;
      }
      final saved = await _applySettings(
        _settings.copyWith(notificationsEnabled: true),
      );
      if (saved && !permissions.exactAlarmsAllowed) {
        _notice =
            'لم يُسمح بالإنذار الدقيق؛ قد تتأخر الإشعارات بعض الدقائق. يمكنك تفعيل ذلك من إعدادات الجهاز.';
        _notify();
      }
      return saved;
    } catch (_) {
      _notice = 'تعذر تفعيل الإشعارات على هذا الجهاز.';
      _notify();
      return false;
    }
  }

  Future<bool> setPrayerNotification(PrayerName prayer, bool enabled) {
    return _applySettings(_settings.withPrayerNotification(prayer, enabled));
  }

  Future<bool> setPrePrayerReminder(bool enabled) {
    return _applySettings(
      _settings.copyWith(prePrayerReminderEnabled: enabled),
    );
  }

  void clearNotice() {
    if (_notice == null) return;
    _notice = null;
    _notify();
  }

  Future<bool> _applySettings(PrayerSettings next) async {
    if (next == _settings) return true;
    try {
      await _settingsRepository.save(next);
    } catch (_) {
      _notice = 'تعذر حفظ إعدادات الصلاة.';
      _notify();
      return false;
    }
    if (_disposed) return false;
    _settings = next;
    _recalculate();
    _notify();
    await _rescheduleNotifications();
    return true;
  }

  void setAppForeground(bool foreground) {
    if (_appForeground == foreground) return;
    _appForeground = foreground;
    if (!foreground) {
      unawaited(_audioPlayer.stop());
    }
    unawaited(_rescheduleNotifications());
    if (foreground) tick();
  }

  Future<void> _rescheduleNotifications() {
    _notificationQueue = _notificationQueue.then((_) {
      if (_disposed) return Future<void>.value();
      return _doRescheduleNotifications();
    });
    return _notificationQueue;
  }

  Future<void> _doRescheduleNotifications() async {
    _suppressedNotificationIds.clear();
    try {
      await _notificationService.initialize();
      await _notificationService.cancelAll();
      if (!_settings.notificationsEnabled) {
        _notify();
        return;
      }
      final now = _now().toUtc();
      final startCivil = prayerCivilDate(now, tunisiaTime: usesTunisiaTime);
      for (var offset = 0; offset < 6; offset++) {
        final date = DateTime.utc(
          startCivil.year,
          startCivil.month,
          startCivil.day + offset,
        );
        final day = _today?.civilDate == date
            ? _today!
            : _calculator.calculate(
                date: date,
                latitude: _settings.latitude,
                longitude: _settings.longitude,
                method: _settings.method,
              );
        for (final prayer in PrayerName.obligatory) {
          if (!_settings.isNotificationEnabled(prayer)) continue;
          final time = day.timeOf(prayer);
          final displayTime = formatPrayerTime(
            time,
            tunisiaTime: usesTunisiaTime,
          );
          if (time.isAfter(now)) {
            await _notificationService.schedule(
              id: prayerNotificationId(date, prayer),
              scheduledAtUtc: time,
              title: 'صلاة ${prayer.arabicLabel}',
              body: 'حان وقت صلاة ${prayer.arabicLabel} • $displayTime',
              withAdhanSound: true,
            );
          }
          if (_settings.prePrayerReminderEnabled) {
            final reminderTime = time.subtract(const Duration(minutes: 10));
            if (reminderTime.isAfter(now)) {
              await _notificationService.schedule(
                id: prayerNotificationId(date, prayer, reminder: true),
                scheduledAtUtc: reminderTime,
                title: 'تذكير قبل الصلاة',
                body:
                    'بعد 10 دقائق موعد صلاة ${prayer.arabicLabel} • $displayTime',
                withAdhanSound: false,
              );
            }
          }
        }
      }
    } catch (_) {
      _notice = 'تعذر جدولة إشعارات الصلاة.';
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    unawaited(_audioPlayer.dispose());
    super.dispose();
  }
}
