import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/location/device_location_service.dart';
import 'package:quran/features/prayer_times/data/adhan_prayer_times_calculator.dart';
import 'package:quran/features/prayer_times/data/repositories/shared_preferences_prayer_settings_repository.dart';
import 'package:quran/features/prayer_times/data/tunisia_cities.dart';
import 'package:quran/features/prayer_times/domain/entities/prayer_settings.dart';
import 'package:quran/features/prayer_times/domain/entities/prayer_time.dart';
import 'package:quran/features/prayer_times/domain/repositories/prayer_settings_repository.dart';
import 'package:quran/features/prayer_times/domain/services/adhan_audio_player.dart';
import 'package:quran/features/prayer_times/domain/services/prayer_notification_service.dart';
import 'package:quran/features/prayer_times/domain/services/prayer_times_calculator.dart';
import 'package:quran/features/prayer_times/presentation/prayer_time_format.dart';
import 'package:quran/features/prayer_times/presentation/prayer_times_controller.dart';
import 'package:quran/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSettingsRepository implements PrayerSettingsRepository {
  _FakeSettingsRepository(this.value);

  PrayerSettings value;
  bool failLoad = false;
  bool failSave = false;
  int saveCalls = 0;

  @override
  Future<PrayerSettings> load() async {
    if (failLoad) throw StateError('load failed');
    return value;
  }

  @override
  Future<void> save(PrayerSettings settings) async {
    saveCalls++;
    if (failSave) throw StateError('save failed');
    value = settings;
  }
}

class _FixedCalculator implements PrayerTimesCalculator {
  @override
  PrayerDay calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required PrayerCalculationMethod method,
  }) {
    final civil = DateTime.utc(date.year, date.month, date.day);
    DateTime at(int hour, int minute) =>
        civil.add(Duration(hours: hour, minutes: minute));
    return PrayerDay(
      civilDate: civil,
      times: {
        PrayerName.fajr: at(5, 0),
        PrayerName.sunrise: at(6, 30),
        PrayerName.dhuhr: at(12, 15),
        PrayerName.asr: at(15, 30),
        PrayerName.maghrib: at(18, 15),
        PrayerName.isha: at(19, 45),
      },
    );
  }
}

class _ScheduledNotification {
  const _ScheduledNotification({
    required this.id,
    required this.at,
    required this.title,
    required this.withAdhanSound,
  });

  final int id;
  final DateTime at;
  final String title;
  final bool withAdhanSound;
}

class _FakeNotificationService implements PrayerNotificationService {
  @override
  bool exactAlarmsAllowed = true;

  bool notificationsGranted = true;
  bool failSchedule = false;
  int initCalls = 0;
  int requestCalls = 0;
  int cancelAllCalls = 0;
  final List<_ScheduledNotification> scheduled = [];
  final List<int> cancelled = [];

  @override
  Future<void> initialize() async {
    initCalls++;
  }

  @override
  Future<PrayerNotificationPermissions> requestPermissions() async {
    requestCalls++;
    return PrayerNotificationPermissions(
      notificationsGranted: notificationsGranted,
      exactAlarmsAllowed: exactAlarmsAllowed,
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
    if (failSchedule) throw StateError('schedule failed');
    scheduled.add(
      _ScheduledNotification(
        id: id,
        at: scheduledAtUtc,
        title: title,
        withAdhanSound: withAdhanSound,
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    scheduled.clear();
  }
}

class _FakeAudioPlayer implements AdhanAudioPlayer {
  _FakeAudioPlayer({this.available = true});

  bool available;
  int availableCalls = 0;
  int stopCalls = 0;
  int disposeCalls = 0;
  final List<bool> played = [];

  @override
  Future<bool> isAvailable() async {
    availableCalls++;
    return available;
  }

  @override
  Future<void> play({required bool fajr}) async {
    played.add(fajr);
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
  }
}

class _FakeLocationService implements DeviceLocationService {
  Future<DeviceLocation> Function() onLoad = () async =>
      const DeviceLocation(latitude: 33.8815, longitude: 10.0982);

  int appSettingsCalls = 0;
  int locationSettingsCalls = 0;

  @override
  Future<DeviceLocation> loadLocation() => onLoad();

  @override
  Future<void> openAppSettings() async {
    appSettingsCalls++;
  }

  @override
  Future<void> openLocationSettings() async {
    locationSettingsCalls++;
  }
}

class _Harness {
  _Harness({
    PrayerSettings settings = const PrayerSettings(),
    DateTime? now,
    bool audioAvailable = true,
  }) : now = now ?? DateTime.utc(2026, 1, 1, 4) {
    repository = _FakeSettingsRepository(settings);
    notificationService = _FakeNotificationService();
    audioPlayer = _FakeAudioPlayer(available: audioAvailable);
    locationService = _FakeLocationService();
    controller = PrayerTimesController(
      settingsRepository: repository,
      calculator: _FixedCalculator(),
      locationService: locationService,
      notificationService: notificationService,
      audioPlayer: audioPlayer,
      now: () => this.now,
      startTicker: false,
    );
  }

  late DateTime now;
  late final _FakeSettingsRepository repository;
  late final _FakeNotificationService notificationService;
  late final _FakeAudioPlayer audioPlayer;
  late final _FakeLocationService locationService;
  late final PrayerTimesController controller;

  Future<void> init() => controller.initialize();

  void dispose() => controller.dispose();
}

PrayerDay _day(int day) {
  DateTime at(int hour, int minute) =>
      DateTime.utc(2026, 1, day).add(Duration(hours: hour, minutes: minute));
  return PrayerDay(
    civilDate: DateTime.utc(2026, 1, day),
    times: {
      PrayerName.fajr: at(5, 0),
      PrayerName.sunrise: at(6, 30),
      PrayerName.dhuhr: at(12, 15),
      PrayerName.asr: at(15, 30),
      PrayerName.maghrib: at(18, 15),
      PrayerName.isha: at(19, 45),
    },
  );
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var index = 0; index < 100; index++) {
    await tester.pump(const Duration(milliseconds: 10));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for $finder');
}

Future<void> _pumpPrayerScreen(WidgetTester tester, _Harness harness) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: PrayerTimesScreen(controller: harness.controller),
    ),
  );
  await _pumpUntil(tester, find.byKey(const ValueKey('next_prayer_card')));
}

Future<void> _scrollAndTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    180,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Prayer times domain', () {
    test('status resolves obligatory prayers and ignores sunrise', () {
      final today = _day(1);
      final tomorrow = _day(2);

      var status = resolvePrayerStatus(
        now: DateTime.utc(2026, 1, 1, 4),
        today: today,
        tomorrow: tomorrow,
      );
      expect(status.currentPrayer, PrayerName.isha);
      expect(status.nextPrayer, PrayerName.fajr);
      expect(status.nextPrayerTime, DateTime.utc(2026, 1, 1, 5));

      status = resolvePrayerStatus(
        now: DateTime.utc(2026, 1, 1, 5),
        today: today,
        tomorrow: tomorrow,
      );
      expect(status.currentPrayer, PrayerName.fajr);
      expect(status.nextPrayer, PrayerName.dhuhr);

      status = resolvePrayerStatus(
        now: DateTime.utc(2026, 1, 1, 6),
        today: today,
        tomorrow: tomorrow,
      );
      expect(status.currentPrayer, PrayerName.fajr);
      expect(status.nextPrayer, PrayerName.dhuhr);

      status = resolvePrayerStatus(
        now: DateTime.utc(2026, 1, 1, 20),
        today: today,
        tomorrow: tomorrow,
      );
      expect(status.currentPrayer, PrayerName.isha);
      expect(status.nextPrayer, PrayerName.fajr);
      expect(status.nextPrayerTime, DateTime.utc(2026, 1, 2, 5));
    });

    test('Adhan calculation returns ordered UTC times for Tunis', () {
      final day = const AdhanPrayerTimesCalculator().calculate(
        date: DateTime.utc(2026, 1, 15),
        latitude: 36.8065,
        longitude: 10.1815,
        method: PrayerCalculationMethod.tunisia,
      );
      final ordered = [
        PrayerName.fajr,
        PrayerName.sunrise,
        PrayerName.dhuhr,
        PrayerName.asr,
        PrayerName.maghrib,
        PrayerName.isha,
      ].map((prayer) => day.timeOf(prayer)).toList();

      expect(ordered.every((time) => time.isUtc), isTrue);
      for (var index = 1; index < ordered.length; index++) {
        expect(ordered[index].isAfter(ordered[index - 1]), isTrue);
      }
      final fajrHourUtc = ordered.first
          .difference(DateTime.utc(2026, 1, 15))
          .inHours;
      expect(fajrHourUtc, inInclusiveRange(3, 7));

      final ummAlQura = const AdhanPrayerTimesCalculator().calculate(
        date: DateTime.utc(2026, 1, 15),
        latitude: 36.8065,
        longitude: 10.1815,
        method: PrayerCalculationMethod.ummAlQura,
      );
      expect(ummAlQura.timeOf(PrayerName.fajr), isNot(ordered.first));
    });

    test(
      'Tunisian formatting uses Africa/Tunis, ASCII digits, and Arabic AM/PM',
      () {
        expect(
          formatPrayerTime(DateTime.utc(2026, 1, 15, 5, 7), tunisiaTime: true),
          '06:07 ص',
        );
        expect(
          formatPrayerTime(
            DateTime.utc(2026, 1, 15, 17, 15),
            tunisiaTime: true,
          ),
          '06:15 م',
        );
        expect(
          formatPrayerTime(DateTime.utc(2026, 1, 15, 11), tunisiaTime: true),
          '12:00 م',
        );
        expect(
          formatPrayerTime(DateTime.utc(2026, 1, 14, 23), tunisiaTime: true),
          '12:00 ص',
        );
        expect(
          prayerCivilDate(DateTime.utc(2026, 1, 15, 23, 30), tunisiaTime: true),
          DateTime.utc(2026, 1, 16),
        );
        expect(
          formatPrayerCountdown(
            const Duration(hours: 1, minutes: 2, seconds: 3),
          ),
          '01:02:03',
        );
        expect(formatPrayerCountdown(const Duration(seconds: -5)), '00:00:00');
      },
    );

    test(
      'shared preferences repository persists and validates settings',
      () async {
        SharedPreferences.setMockInitialValues({});
        final preferences = await SharedPreferences.getInstance();
        final repository = SharedPreferencesPrayerSettingsRepository(
          preferences,
        );

        expect(await repository.load(), const PrayerSettings());
        final updated = settingsForCity(
          const PrayerSettings(
            notificationsEnabled: true,
            method: PrayerCalculationMethod.egypt,
          ),
          findTunisiaCity('sfax')!,
        ).copyWith(prePrayerReminderEnabled: true, fajrNotification: false);
        await repository.save(updated);
        expect(await repository.load(), updated);

        SharedPreferences.setMockInitialValues({
          'prayer_latitude': 120.0,
          'prayer_longitude': 10.0,
          'prayer_method': 'invalid',
        });
        final reloaded = await SharedPreferencesPrayerSettingsRepository(
          await SharedPreferences.getInstance(),
        ).load();
        expect(reloaded.latitude, const PrayerSettings().latitude);
        expect(reloaded.longitude, const PrayerSettings().longitude);
        expect(reloaded.method, PrayerCalculationMethod.tunisia);
      },
    );
  });

  group('Prayer times controller', () {
    test('initializes schedule with six days of obligatory prayers', () async {
      final harness = _Harness(
        settings: const PrayerSettings(notificationsEnabled: true),
      );
      addTearDown(harness.dispose);

      await harness.init();

      expect(harness.controller.loading, isFalse);
      expect(harness.controller.status!.nextPrayer, PrayerName.fajr);
      expect(harness.controller.remaining, const Duration(hours: 1));
      expect(harness.notificationService.scheduled, hasLength(30));
      expect(
        harness.notificationService.scheduled.map((entry) => entry.id).toSet(),
        hasLength(30),
      );
      expect(
        harness.notificationService.scheduled
            .map((entry) => entry.at)
            .every(
              (time) =>
                  time.isAtSameMomentAs(harness.now) ||
                  time.isAfter(harness.now),
            ),
        isTrue,
      );
      expect(
        harness.notificationService.scheduled.every(
          (entry) => entry.withAdhanSound && !entry.title.contains('الشروق'),
        ),
        isTrue,
      );
      expect(
        harness.notificationService.scheduled.last.at,
        DateTime.utc(2026, 1, 6, 19, 45),
      );
      expect(harness.audioPlayer.availableCalls, 1);
    });

    test(
      'notification opt-in respects denied permission and exact fallback',
      () async {
        final denied = _Harness();
        addTearDown(denied.dispose);
        denied.notificationService.notificationsGranted = false;
        await denied.init();

        expect(await denied.controller.setNotificationsEnabled(true), isFalse);
        expect(denied.controller.settings.notificationsEnabled, isFalse);
        expect(denied.repository.saveCalls, 0);
        expect(denied.controller.notice, contains('لم يُسمح بالإشعارات'));

        final inexact = _Harness();
        addTearDown(inexact.dispose);
        inexact.notificationService.exactAlarmsAllowed = false;
        await inexact.init();

        expect(await inexact.controller.setNotificationsEnabled(true), isTrue);
        expect(inexact.controller.settings.notificationsEnabled, isTrue);
        expect(inexact.repository.value.notificationsEnabled, isTrue);
        expect(inexact.controller.notice, contains('الإنذار الدقيق'));
        expect(inexact.notificationService.scheduled, hasLength(30));
        expect(await inexact.controller.setNotificationsEnabled(false), isTrue);
        expect(inexact.notificationService.scheduled, isEmpty);
        expect(inexact.audioPlayer.stopCalls, greaterThanOrEqualTo(1));
      },
    );

    test(
      'pre-prayer reminders add distinct notifications for each prayer',
      () async {
        final harness = _Harness(
          settings: const PrayerSettings(
            notificationsEnabled: true,
            prePrayerReminderEnabled: true,
          ),
        );
        addTearDown(harness.dispose);

        await harness.init();

        expect(harness.notificationService.scheduled, hasLength(60));
        expect(
          harness.notificationService.scheduled
              .map((entry) => entry.id)
              .toSet(),
          hasLength(60),
        );
        final reminders = harness.notificationService.scheduled
            .where((entry) => !entry.withAdhanSound)
            .toList();
        expect(reminders, hasLength(30));
        expect(reminders.first.title, 'تذكير قبل الصلاة');
        expect(reminders.first.at, DateTime.utc(2026, 1, 1, 4, 50));
      },
    );

    test('settings changes persist and reschedule notifications', () async {
      final harness = _Harness(
        settings: const PrayerSettings(notificationsEnabled: true),
      );
      addTearDown(harness.dispose);
      await harness.init();

      expect(
        await harness.controller.selectCity(findTunisiaCity('sfax')!),
        isTrue,
      );
      expect(harness.controller.settings.cityId, 'sfax');
      expect(harness.controller.settings.locationLabel, 'صفاقس');
      expect(harness.controller.usesTunisiaTime, isTrue);
      expect(harness.repository.value.cityId, 'sfax');
      expect(harness.notificationService.scheduled, hasLength(30));
      expect(
        harness.notificationService.scheduled.last.at,
        DateTime.utc(2026, 1, 6, 19, 45),
      );

      expect(
        await harness.controller.setMethod(PrayerCalculationMethod.egypt),
        isTrue,
      );
      expect(harness.controller.settings.method, PrayerCalculationMethod.egypt);
      expect(harness.repository.value.method, PrayerCalculationMethod.egypt);
      expect(
        await harness.controller.setPrayerNotification(PrayerName.fajr, false),
        isTrue,
      );
      expect(
        harness.repository.value.isNotificationEnabled(PrayerName.fajr),
        isFalse,
      );
      expect(harness.notificationService.scheduled, hasLength(24));
      expect(
        harness.notificationService.scheduled.where(
          (entry) => entry.title == 'صلاة الفجر',
        ),
        isEmpty,
      );
    });

    test('failed save keeps previous settings and reports notice', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);
      await harness.init();
      harness.repository.failSave = true;

      expect(
        await harness.controller.selectCity(findTunisiaCity('sfax')!),
        isFalse,
      );
      expect(harness.controller.settings.cityId, 'tunis');
      expect(harness.repository.value.cityId, 'tunis');
      expect(harness.controller.notice, contains('تعذر حفظ إعدادات الصلاة'));
    });

    test(
      'current location switches to automatic mode and handles failures',
      () async {
        final harness = _Harness();
        addTearDown(harness.dispose);
        await harness.init();

        harness.locationService.onLoad = () async =>
            throw const DeviceLocationException(
              LocationFailure.permissionDenied,
            );
        expect(
          await harness.controller.useCurrentLocation(),
          LocationFailure.permissionDenied,
        );
        expect(
          harness.controller.settings.locationMode,
          PrayerLocationMode.manual,
        );
        expect(harness.repository.value.cityId, 'tunis');
        expect(harness.repository.saveCalls, 0);

        harness.locationService.onLoad = () async =>
            const DeviceLocation(latitude: 33.8815, longitude: 10.0982);
        expect(await harness.controller.useCurrentLocation(), isNull);
        expect(
          harness.controller.settings.locationMode,
          PrayerLocationMode.automatic,
        );
        expect(harness.controller.settings.locationLabel, 'موقعي الحالي');
        expect(harness.controller.settings.latitude, 33.8815);
        expect(harness.controller.settings.longitude, 10.0982);
        expect(harness.controller.usesTunisiaTime, isFalse);
        expect(
          harness.repository.value.locationMode,
          PrayerLocationMode.automatic,
        );

        await harness.controller.openAppSettings();
        await harness.controller.openLocationSettings();
        expect(harness.locationService.appSettingsCalls, 1);
        expect(harness.locationService.locationSettingsCalls, 1);
      },
    );

    test(
      'foreground transition suppresses notification and plays full Adhan once',
      () async {
        final harness = _Harness(
          settings: const PrayerSettings(notificationsEnabled: true),
          now: DateTime.utc(2026, 1, 1, 4, 59),
        );
        addTearDown(harness.dispose);
        await harness.init();

        final fajrId = prayerNotificationId(
          DateTime.utc(2026, 1, 1),
          PrayerName.fajr,
        );
        harness.now = DateTime.utc(2026, 1, 1, 5);
        harness.controller.tick();
        await pumpEventQueue();
        expect(harness.notificationService.cancelled, contains(fajrId));
        expect(harness.audioPlayer.played, [true]);

        harness.now = DateTime.utc(2026, 1, 1, 5, 0, 1);
        harness.controller.tick();
        await pumpEventQueue();
        expect(harness.audioPlayer.played, [true]);
        expect(harness.controller.status!.currentPrayer, PrayerName.fajr);
        expect(harness.controller.status!.nextPrayer, PrayerName.dhuhr);
      },
    );

    test(
      'background or missing audio does not play or cancel notification',
      () async {
        final background = _Harness(
          settings: const PrayerSettings(notificationsEnabled: true),
          now: DateTime.utc(2026, 1, 1, 4, 59),
        );
        addTearDown(background.dispose);
        await background.init();
        background.controller.setAppForeground(false);
        await pumpEventQueue();
        background.now = DateTime.utc(2026, 1, 1, 5);
        background.controller.tick();
        await pumpEventQueue();
        expect(background.audioPlayer.played, isEmpty);
        expect(background.notificationService.cancelled, isEmpty);

        final silent = _Harness(
          settings: const PrayerSettings(notificationsEnabled: true),
          now: DateTime.utc(2026, 1, 1, 4, 59),
          audioAvailable: false,
        );
        addTearDown(silent.dispose);
        await silent.init();
        silent.now = DateTime.utc(2026, 1, 1, 5);
        silent.controller.tick();
        await pumpEventQueue();
        expect(silent.audioPlayer.played, isEmpty);
        expect(silent.notificationService.cancelled, isEmpty);
      },
    );

    test(
      'midnight recalculates the next day and extends schedule horizon',
      () async {
        final harness = _Harness(
          settings: const PrayerSettings(notificationsEnabled: true),
          now: DateTime.utc(2026, 1, 1, 22, 59),
        );
        addTearDown(harness.dispose);
        await harness.init();
        expect(harness.controller.today!.civilDate, DateTime.utc(2026, 1, 1));
        expect(harness.controller.status!.nextPrayer, PrayerName.fajr);
        expect(
          harness.controller.status!.nextPrayerTime,
          DateTime.utc(2026, 1, 2, 5),
        );

        harness.now = DateTime.utc(2026, 1, 1, 23);
        harness.controller.tick();
        await pumpEventQueue();
        expect(harness.controller.today!.civilDate, DateTime.utc(2026, 1, 2));
        expect(harness.notificationService.scheduled, hasLength(30));
        expect(
          harness.notificationService.scheduled.last.at,
          DateTime.utc(2026, 1, 7, 19, 45),
        );
      },
    );
  });

  group('Prayer times screens', () {
    testWidgets('show times, countdown, settings, and persist changes', (
      tester,
    ) async {
      final harness = _Harness();
      addTearDown(harness.dispose);
      await harness.init();
      await _pumpPrayerScreen(tester, harness);

      expect(find.text('مواقيت الصلاة'), findsOneWidget);
      expect(find.text('تونس'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('next_prayer_name')))
            .data,
        'الفجر',
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('next_prayer_time')))
            .data,
        '06:00 ص',
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('prayer_countdown')))
            .data,
        '01:00:00',
      );
      expect(find.text('الشروق'), findsOneWidget);
      expect(find.byKey(const ValueKey('prayer_row_sunrise')), findsOneWidget);
      expect(find.text('الصلاة الحالية: العشاء'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('prayer_settings_button')));
      await tester.pumpAndSettle();
      expect(find.text('إعدادات مواقيت الصلاة'), findsOneWidget);

      await _scrollAndTap(
        tester,
        find.byKey(const ValueKey('prayer_city_tunis')),
      );
      await tester.tap(find.text('صفاقس').last);
      await tester.pumpAndSettle();
      expect(harness.controller.settings.cityId, 'sfax');
      expect(harness.repository.value.cityId, 'sfax');

      await _scrollAndTap(
        tester,
        find.byKey(const ValueKey('prayer_method_tunisia')),
      );
      await tester.tap(find.text('مصر').last);
      await tester.pumpAndSettle();
      expect(harness.controller.settings.method, PrayerCalculationMethod.egypt);
      expect(harness.repository.value.method, PrayerCalculationMethod.egypt);

      await _scrollAndTap(
        tester,
        find.byKey(const ValueKey('prayer_notifications_switch')),
      );
      expect(harness.controller.settings.notificationsEnabled, isTrue);
      expect(harness.repository.value.notificationsEnabled, isTrue);
      expect(harness.notificationService.scheduled, isNotEmpty);

      await _scrollAndTap(
        tester,
        find.byKey(const ValueKey('prayer_toggle_fajr')),
      );
      expect(harness.controller.settings.fajrNotification, isFalse);
      expect(harness.repository.value.fajrNotification, isFalse);
      expect(
        harness.notificationService.scheduled.where(
          (entry) => entry.title == 'صلاة الفجر',
        ),
        isEmpty,
      );
    });

    testWidgets('settings report location failure actions', (tester) async {
      final harness = _Harness();
      addTearDown(harness.dispose);
      await harness.init();
      harness.locationService.onLoad = () async =>
          throw const DeviceLocationException(
            LocationFailure.permissionDeniedForever,
          );
      await _pumpPrayerScreen(tester, harness);

      await tester.tap(find.byKey(const ValueKey('prayer_settings_button')));
      await tester.pumpAndSettle();
      await _scrollAndTap(
        tester,
        find.byKey(const ValueKey('use_current_location')),
      );

      expect(find.textContaining('إذن الموقع مرفوض نهائيًا'), findsOneWidget);
      expect(find.text('فتح إعدادات التطبيق'), findsOneWidget);
      await tester.tap(find.text('فتح إعدادات التطبيق'));
      await tester.pumpAndSettle();
      expect(harness.locationService.appSettingsCalls, 1);

      harness.locationService.onLoad = () async =>
          throw const DeviceLocationException(LocationFailure.serviceDisabled);
      await _scrollAndTap(
        tester,
        find.byKey(const ValueKey('use_current_location')),
      );
      expect(find.textContaining('خدمات الموقع غير مفعّلة'), findsOneWidget);
      await tester.tap(find.text('فتح إعدادات الموقع'));
      await tester.pumpAndSettle();
      expect(harness.locationService.locationSettingsCalls, 1);
    });

    testWidgets('settings show notice when notification permission is denied', (
      tester,
    ) async {
      final harness = _Harness();
      addTearDown(harness.dispose);
      await harness.init();
      harness.notificationService.notificationsGranted = false;
      await _pumpPrayerScreen(tester, harness);

      await tester.tap(find.byKey(const ValueKey('prayer_settings_button')));
      await tester.pumpAndSettle();
      await _scrollAndTap(
        tester,
        find.byKey(const ValueKey('prayer_notifications_switch')),
      );

      expect(harness.controller.settings.notificationsEnabled, isFalse);
      expect(harness.controller.notice, contains('لم يُسمح بالإشعارات'));
      await tester.scrollUntilVisible(
        find.textContaining('لم يُسمح بالإشعارات'),
        -180,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.textContaining('لم يُسمح بالإشعارات'), findsOneWidget);
    });
  });
}
