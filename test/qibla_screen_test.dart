import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qibla_math/qibla_math.dart';
import 'package:quran/core/location/device_location_service.dart';
import 'package:quran/features/qibla/domain/qibla_orientation.dart';
import 'package:quran/features/qibla/domain/qibla_services.dart';
import 'package:quran/features/qibla/presentation/screens/qibla_screen.dart';

const _cairo = DeviceLocation(latitude: 30.0444, longitude: 31.2357);
const _anchorage = DeviceLocation(latitude: 61.2181, longitude: -149.9003);
const _arctic = DeviceLocation(latitude: 86.5, longitude: 164);

class _FakeQiblaLocationService implements DeviceLocationService {
  _FakeQiblaLocationService(this.handler);

  Future<DeviceLocation> Function() handler;
  int loadCalls = 0;
  int openAppSettingsCalls = 0;
  int openLocationSettingsCalls = 0;

  @override
  Future<DeviceLocation> loadLocation() {
    loadCalls++;
    return handler();
  }

  @override
  Future<void> openAppSettings() async {
    openAppSettingsCalls++;
  }

  @override
  Future<void> openLocationSettings() async {
    openLocationSettingsCalls++;
  }
}

class _FakeQiblaCompassService implements QiblaCompassService {
  _FakeQiblaCompassService({
    this.headingIsTrueNorth = true,
    this.available = true,
  });

  @override
  final bool headingIsTrueNorth;

  bool available;
  int availabilityCalls = 0;
  final StreamController<QiblaCompassReading> controller =
      StreamController<QiblaCompassReading>.broadcast();

  @override
  Future<bool> isAvailable() async {
    availabilityCalls++;
    return available;
  }

  @override
  Stream<QiblaCompassReading> get readings => controller.stream;

  Future<void> dispose() => controller.close();
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required _FakeQiblaLocationService location,
  required _FakeQiblaCompassService compass,
}) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(compass.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: QiblaScreen(locationService: location, compassService: compass),
      ),
    ),
  );
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var index = 0; index < 100; index++) {
    await tester.pump(const Duration(milliseconds: 10));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for $finder');
}

Future<void> _waitForCompass(
  WidgetTester tester,
  _FakeQiblaLocationService location,
  _FakeQiblaCompassService compass,
) async {
  await _pumpScreen(tester, location: location, compass: compass);
  await _pumpUntil(tester, find.text('جارٍ قراءة البوصلة...'));
}

Future<void> _emit(
  WidgetTester tester,
  _FakeQiblaCompassService compass,
  double heading, {
  bool needsCalibration = false,
  double? accuracy,
}) async {
  compass.controller.add(
    QiblaCompassReading(
      heading: heading,
      needsCalibration: needsCalibration,
      accuracy: accuracy,
    ),
  );
  await tester.pump();
  await tester.pump();
}

double _needleTurns(WidgetTester tester) {
  return tester
      .widget<AnimatedRotation>(find.byKey(const Key('qibla_needle')))
      .turns;
}

_FakeQiblaLocationService _fixedLocation(DeviceLocation location) {
  return _FakeQiblaLocationService(() async => location);
}

void main() {
  group('QiblaScreen', () {
    testWidgets(
      'shows loading, then bearing, instruction, and needle rotation',
      (tester) async {
        final locationCompleter = Completer<DeviceLocation>();
        final location = _FakeQiblaLocationService(
          () => locationCompleter.future,
        );
        final compass = _FakeQiblaCompassService();

        await _pumpScreen(tester, location: location, compass: compass);
        await tester.pump();
        expect(find.text('جارٍ تحديد موقعك واتجاه القبلة...'), findsOneWidget);

        locationCompleter.complete(_cairo);
        await _pumpUntil(tester, find.text('جارٍ قراءة البوصلة...'));
        expect(location.loadCalls, 1);

        await _emit(tester, compass, 0);

        final bearing = preciseQiblaBearing(_cairo.latitude, _cairo.longitude);
        expect(
          tester.widget<Text>(find.byKey(const Key('qibla_bearing'))).data,
          '${bearing.round()}°',
        );
        expect(
          _needleTurns(tester) * 360,
          closeTo(
            qiblaNeedleAngle(trueHeading: 0, qiblaBearing: bearing),
            0.001,
          ),
        );
        expect(find.textContaining('إلى اليمين'), findsOneWidget);
        expect(find.text('أنت تواجه القبلة'), findsNothing);
      },
    );

    testWidgets('shows alignment when facing the Qibla', (tester) async {
      final location = _fixedLocation(_cairo);
      final compass = _FakeQiblaCompassService();
      await _waitForCompass(tester, location, compass);

      final bearing = preciseQiblaBearing(_cairo.latitude, _cairo.longitude);
      await _emit(tester, compass, bearing);

      expect(find.text('أنت تواجه القبلة'), findsOneWidget);
      expect(find.textContaining('أدر الهاتف'), findsNothing);
      expect(find.text('دقة البوصلة: غير معروفة'), findsOneWidget);
    });

    testWidgets('withholds alignment when compass accuracy is poor', (
      tester,
    ) async {
      final compass = _FakeQiblaCompassService();
      await _waitForCompass(tester, _fixedLocation(_cairo), compass);
      final bearing = preciseQiblaBearing(_cairo.latitude, _cairo.longitude);

      await _emit(tester, compass, bearing, accuracy: 30);
      expect(find.text('دقة البوصلة منخفضة: ±30°'), findsOneWidget);
      expect(
        find.text('البوصلة تشير نحو القبلة، لكن دقتها منخفضة'),
        findsOneWidget,
      );
      expect(find.text('أنت تواجه القبلة'), findsNothing);

      await _emit(tester, compass, bearing, accuracy: 8);
      expect(find.text('دقة البوصلة التقريبية: ±8°'), findsOneWidget);
      expect(find.text('أنت تواجه القبلة'), findsOneWidget);
    });

    testWidgets('corrects magnetic heading to true north for Android', (
      tester,
    ) async {
      final location = _fixedLocation(_anchorage);
      final compass = _FakeQiblaCompassService(headingIsTrueNorth: false);
      await _waitForCompass(tester, location, compass);

      final bearing = preciseQiblaBearing(
        _anchorage.latitude,
        _anchorage.longitude,
      );
      final field = WorldMagneticModel.wmm2025.calculate(
        latitude: _anchorage.latitude,
        longitude: _anchorage.longitude,
        decimalYear: decimalYear(DateTime.now()),
        allowOutsideValidityPeriod: true,
      );
      final trueHeading = trueHeadingFromMagnetic(100, field.declination);
      final expectedTurns =
          qiblaNeedleAngle(trueHeading: trueHeading, qiblaBearing: bearing) /
          360;

      await _emit(tester, compass, 100);

      expect(_needleTurns(tester) * 360, closeTo(expectedTurns * 360, 0.001));
      final uncorrectedTurns =
          qiblaNeedleAngle(trueHeading: 100, qiblaBearing: bearing) / 360;
      final difference = normalizeDegrees(
        normalizeDegrees(_needleTurns(tester) * 360) -
            normalizeDegrees(uncorrectedTurns * 360),
      );
      expect(difference, greaterThan(5));
      expect(difference, lessThan(355));
    });

    testWidgets('crosses north without spinning backwards', (tester) async {
      const northLocation = DeviceLocation(
        latitude: 10,
        longitude: kaabaLongitude,
      );
      final location = _fixedLocation(northLocation);
      final compass = _FakeQiblaCompassService();
      await _waitForCompass(tester, location, compass);

      await _emit(tester, compass, 1);
      final first = _needleTurns(tester);
      expect(first, closeTo(359 / 360, 0.001));

      await _emit(tester, compass, 359);
      final second = _needleTurns(tester);
      expect(second, greaterThan(first));
      expect(second - first, lessThan(0.05));

      await _emit(tester, compass, 359);
      final third = _needleTurns(tester);
      expect(third, greaterThan(second));
      expect(third - second, lessThan(0.05));
    });

    testWidgets('shows and hides the calibration hint', (tester) async {
      final compass = _FakeQiblaCompassService();
      await _waitForCompass(tester, _fixedLocation(_cairo), compass);

      await _emit(tester, compass, 0, needsCalibration: true);
      expect(
        find.text('حرّك الهاتف على شكل 8 لمعايرة البوصلة.'),
        findsOneWidget,
      );

      await _emit(tester, compass, 0);
      expect(find.text('حرّك الهاتف على شكل 8 لمعايرة البوصلة.'), findsNothing);
    });

    testWidgets('warns when the compass is unreliable near the pole', (
      tester,
    ) async {
      final arcticField = WorldMagneticModel.wmm2025.calculate(
        latitude: _arctic.latitude,
        longitude: _arctic.longitude,
        decimalYear: decimalYear(DateTime.now()),
        allowOutsideValidityPeriod: true,
      );
      expect(arcticField.compassReliability, CompassReliability.unreliable);

      final compass = _FakeQiblaCompassService();
      await _waitForCompass(tester, _fixedLocation(_arctic), compass);
      await _emit(
        tester,
        compass,
        preciseQiblaBearing(_arctic.latitude, _arctic.longitude),
      );

      expect(
        find.byKey(const Key('qibla_reliability_warning')),
        findsOneWidget,
      );
      expect(
        find.text('البوصلة غير موثوقة في هذه المنطقة القريبة من القطب.'),
        findsOneWidget,
      );
      expect(find.text('أنت تواجه القبلة'), findsNothing);
      expect(
        find.textContaining('تعذّر الاعتماد على البوصلة هنا'),
        findsOneWidget,
      );
    });

    testWidgets(
      'opens location settings when services are disabled and retries',
      (tester) async {
        var calls = 0;
        final location = _FakeQiblaLocationService(() async {
          calls++;
          if (calls == 1) {
            throw const DeviceLocationException(
              LocationFailure.serviceDisabled,
            );
          }
          return _cairo;
        });
        final compass = _FakeQiblaCompassService();
        await _pumpScreen(tester, location: location, compass: compass);
        await _pumpUntil(tester, find.text('خدمات الموقع غير مفعّلة'));
        expect(find.text('فتح إعدادات الموقع'), findsOneWidget);

        await tester.tap(find.text('فتح إعدادات الموقع'));
        await tester.pump();
        await _pumpUntil(tester, find.text('جارٍ قراءة البوصلة...'));

        expect(location.openLocationSettingsCalls, 1);
        expect(location.loadCalls, 2);
        expect(find.text('خدمات الموقع غير مفعّلة'), findsNothing);
      },
    );

    testWidgets('shows denied and unavailable states and retries', (
      tester,
    ) async {
      var calls = 0;
      final location = _FakeQiblaLocationService(() async {
        calls++;
        if (calls == 1) {
          throw const DeviceLocationException(LocationFailure.permissionDenied);
        }
        if (calls == 2) {
          throw const DeviceLocationException(LocationFailure.unavailable);
        }
        return _cairo;
      });
      final compass = _FakeQiblaCompassService();
      await _pumpScreen(tester, location: location, compass: compass);

      await _pumpUntil(tester, find.text('لم يُمنح إذن الموقع'));
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();
      await _pumpUntil(tester, find.text('تعذّر تحديد موقعك'));
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();
      await _pumpUntil(tester, find.text('جارٍ قراءة البوصلة...'));

      expect(location.loadCalls, 3);
      expect(find.text('لم يُمنح إذن الموقع'), findsNothing);
      expect(find.text('تعذّر تحديد موقعك'), findsNothing);
    });

    testWidgets('opens app settings when permission is denied forever', (
      tester,
    ) async {
      final location = _FakeQiblaLocationService(
        () async => throw const DeviceLocationException(
          LocationFailure.permissionDeniedForever,
        ),
      );
      final compass = _FakeQiblaCompassService();
      await _pumpScreen(tester, location: location, compass: compass);
      await _pumpUntil(tester, find.text('إذن الموقع مرفوض نهائيًا'));

      await tester.tap(find.text('فتح إعدادات التطبيق'));
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(location.openAppSettingsCalls, 1);
      expect(location.loadCalls, 2);
      expect(find.text('إذن الموقع مرفوض نهائيًا'), findsOneWidget);
    });

    testWidgets('shows unavailable when the device has no compass', (
      tester,
    ) async {
      final location = _fixedLocation(_cairo);
      final compass = _FakeQiblaCompassService(available: false);
      await _pumpScreen(tester, location: location, compass: compass);

      await _pumpUntil(tester, find.text('البوصلة غير متاحة'));
      expect(compass.availabilityCalls, 1);
      expect(find.text('إعادة المحاولة'), findsNothing);
    });

    testWidgets('shows unavailable when the compass stream errors', (
      tester,
    ) async {
      final location = _fixedLocation(_cairo);
      final compass = _FakeQiblaCompassService();
      await _waitForCompass(tester, location, compass);

      compass.controller.addError(StateError('sensor failed'));
      await tester.pump();
      await tester.pump();

      expect(find.text('البوصلة غير متاحة'), findsOneWidget);
    });

    testWidgets('cancels the compass subscription when disposed', (
      tester,
    ) async {
      final location = _fixedLocation(_cairo);
      final compass = _FakeQiblaCompassService();
      await _waitForCompass(tester, location, compass);
      await _emit(tester, compass, 0);
      expect(compass.controller.hasListener, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(compass.controller.hasListener, isFalse);
    });
  });
}
