import 'package:qibla_math/qibla_math.dart';

const double qiblaAlignmentEnterDegrees = 3;
const double qiblaAlignmentExitDegrees = 5;
const double qiblaAlignmentAccuracyLimitDegrees = 15;

double preciseQiblaBearing(double latitude, double longitude) {
  try {
    return vincentyInverse(
      latitude,
      longitude,
      kaabaLatitude,
      kaabaLongitude,
    ).initialBearing;
  } on VincentyConvergenceException {
    return qiblaBearing(latitude, longitude);
  }
}

bool isQiblaAligned({
  required double qiblaOffsetDegrees,
  required bool wasAligned,
  required bool compassReliable,
  double? accuracyDegrees,
}) {
  if (!compassReliable) return false;
  if (accuracyDegrees != null &&
      accuracyDegrees > qiblaAlignmentAccuracyLimitDegrees) {
    return false;
  }
  final tolerance = wasAligned
      ? qiblaAlignmentExitDegrees
      : qiblaAlignmentEnterDegrees;
  return qiblaOffsetDegrees.abs() <= tolerance;
}

class AdaptiveQiblaHeadingFilter {
  static const _stillAlpha = 0.08;
  static const _movingAlpha = 0.45;
  static const _poorAccuracyAlphaScale = 0.55;
  static const _stillThresholdDegrees = 1.5;
  static const _fullResponseDegrees = 12.0;
  static const _poorAccuracyLowerBoundDegrees = 15.0;
  static const _poorAccuracyUpperBoundDegrees = 40.0;

  double? _heading;

  double? get heading => _heading;

  double add({required double degrees, double? accuracy}) {
    final previous = _heading;
    if (previous == null) {
      return _heading = normalizeDegrees(degrees);
    }
    final delta = signedAngleDifference(degrees, previous);
    final speed =
        ((delta.abs() - _stillThresholdDegrees) /
                (_fullResponseDegrees - _stillThresholdDegrees))
            .clamp(0.0, 1.0);
    var alpha = _stillAlpha + (_movingAlpha - _stillAlpha) * speed;
    final acc = accuracy;
    if (acc != null && acc > _poorAccuracyLowerBoundDegrees) {
      final badness =
          ((acc - _poorAccuracyLowerBoundDegrees) /
                  (_poorAccuracyUpperBoundDegrees -
                      _poorAccuracyLowerBoundDegrees))
              .clamp(0.0, 1.0);
      alpha *= 1 - (1 - _poorAccuracyAlphaScale) * badness;
    }
    return _heading = normalizeDegrees(previous + alpha * delta);
  }

  void reset() => _heading = null;
}
