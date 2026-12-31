import 'package:flutter_test/flutter_test.dart';
import 'package:qibla_math/qibla_math.dart';
import 'package:quran/features/qibla/domain/qibla_orientation.dart';

void main() {
  group('preciseQiblaBearing', () {
    test('uses the WGS-84 geodesic for normal locations', () {
      const latitude = 30.0444;
      const longitude = 31.2357;
      final ellipsoid = vincentyInverse(
        latitude,
        longitude,
        kaabaLatitude,
        kaabaLongitude,
      ).initialBearing;
      final spherical = qiblaBearing(latitude, longitude);

      expect(preciseQiblaBearing(latitude, longitude), ellipsoid);
      expect((ellipsoid - spherical).abs(), greaterThan(0.01));
    });

    test('falls back to the spherical bearing at the antipode', () {
      const latitude = -kaabaLatitude;
      const longitude = kaabaLongitude - 180;

      expect(
        () =>
            vincentyInverse(latitude, longitude, kaabaLatitude, kaabaLongitude),
        throwsA(isA<VincentyConvergenceException>()),
      );
      expect(
        preciseQiblaBearing(latitude, longitude),
        qiblaBearing(latitude, longitude),
      );
    });
  });

  group('isQiblaAligned', () {
    test('uses enter and exit hysteresis', () {
      expect(
        isQiblaAligned(
          qiblaOffsetDegrees: 3,
          wasAligned: false,
          compassReliable: true,
        ),
        isTrue,
      );
      expect(
        isQiblaAligned(
          qiblaOffsetDegrees: 4,
          wasAligned: false,
          compassReliable: true,
        ),
        isFalse,
      );
      expect(
        isQiblaAligned(
          qiblaOffsetDegrees: 4,
          wasAligned: true,
          compassReliable: true,
        ),
        isTrue,
      );
      expect(
        isQiblaAligned(
          qiblaOffsetDegrees: 5,
          wasAligned: true,
          compassReliable: true,
        ),
        isTrue,
      );
      expect(
        isQiblaAligned(
          qiblaOffsetDegrees: 6,
          wasAligned: true,
          compassReliable: true,
        ),
        isFalse,
      );
    });

    test('rejects poor accuracy and unreliable compasses', () {
      expect(
        isQiblaAligned(
          qiblaOffsetDegrees: 0,
          wasAligned: false,
          compassReliable: true,
          accuracyDegrees: 30,
        ),
        isFalse,
      );
      expect(
        isQiblaAligned(
          qiblaOffsetDegrees: 0,
          wasAligned: false,
          compassReliable: true,
          accuracyDegrees: 15,
        ),
        isTrue,
      );
      expect(
        isQiblaAligned(
          qiblaOffsetDegrees: 0,
          wasAligned: false,
          compassReliable: false,
        ),
        isFalse,
      );
    });
  });

  group('AdaptiveQiblaHeadingFilter', () {
    test('seeds normalized heading and smooths small movements', () {
      final filter = AdaptiveQiblaHeadingFilter();

      expect(filter.add(degrees: 359), closeTo(359, 1e-9));
      final next = filter.add(degrees: 1);
      expect(next, greaterThan(359));
      expect(next, lessThan(359.5));
      expect(filter.add(degrees: 1), greaterThan(next));
    });

    test('responds quickly to large turns and wraps north', () {
      final filter = AdaptiveQiblaHeadingFilter();
      filter.add(degrees: 0);
      expect(filter.add(degrees: 40), closeTo(18, 0.01));

      final wrap = AdaptiveQiblaHeadingFilter();
      wrap.add(degrees: 350);
      expect(wrap.add(degrees: 10), closeTo(359, 0.01));
    });

    test('smooths more when accuracy is poor', () {
      final good = AdaptiveQiblaHeadingFilter()..add(degrees: 0);
      final poor = AdaptiveQiblaHeadingFilter()..add(degrees: 0);

      final goodHeading = good.add(degrees: 40, accuracy: 5);
      final poorHeading = poor.add(degrees: 40, accuracy: 40);

      expect(goodHeading, closeTo(18, 0.01));
      expect(poorHeading, closeTo(9.9, 0.01));
      expect(poorHeading, lessThan(goodHeading));
    });

    test('reset forgets history', () {
      final filter = AdaptiveQiblaHeadingFilter()..add(degrees: 0);
      filter.reset();

      expect(filter.add(degrees: 120), 120);
    });
  });
}
