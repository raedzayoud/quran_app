import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:qibla_math/qibla_math.dart';

import '../../../../core/location/device_location_service.dart';
import '../../../../shared/widgets/status_view.dart';
import '../widgets/qibla_compass_dial.dart';
import '../../data/device_qibla_services.dart';
import '../../domain/qibla_orientation.dart';
import '../../domain/qibla_services.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({
    super.key,
    this.locationService = const GeolocatorDeviceLocationService(),
    this.compassService = const FlutterQiblaCompassService(),
  });

  final DeviceLocationService locationService;
  final QiblaCompassService compassService;

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  final AdaptiveQiblaHeadingFilter _headingFilter =
      AdaptiveQiblaHeadingFilter();
  StreamSubscription<QiblaCompassReading>? _subscription;

  bool _loading = true;
  bool _headingReady = false;
  bool _compassUnavailable = false;
  bool _needsCalibration = false;
  bool _aligned = false;
  LocationFailure? _locationFailure;
  double? _bearing;
  double? _declination;
  double? _accuracy;
  CompassReliability? _reliability;
  double _needleAngle = 0;
  double _qiblaOffset = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  Future<void> _load() async {
    final previous = _subscription;
    _subscription = null;
    if (previous != null) await previous.cancel();
    if (!mounted) return;

    setState(() {
      _loading = true;
      _headingReady = false;
      _compassUnavailable = false;
      _needsCalibration = false;
      _aligned = false;
      _locationFailure = null;
      _bearing = null;
      _declination = null;
      _accuracy = null;
      _reliability = null;
      _needleAngle = 0;
      _qiblaOffset = 0;
      _headingFilter.reset();
    });

    try {
      final location = await widget.locationService.loadLocation();
      if (!mounted) return;

      final bearing = preciseQiblaBearing(
        location.latitude,
        location.longitude,
      );
      // shortcut: WMM2025 is valid 2025-2030; outside that range declination is extrapolated.
      final field = WorldMagneticModel.wmm2025.calculate(
        latitude: location.latitude,
        longitude: location.longitude,
        decimalYear: decimalYear(DateTime.now()),
        allowOutsideValidityPeriod: true,
      );
      final available = await widget.compassService.isAvailable();
      if (!mounted) return;

      if (!available) {
        setState(() {
          _loading = false;
          _compassUnavailable = true;
          _bearing = bearing;
          _declination = field.declination;
          _reliability = field.compassReliability;
        });
        return;
      }

      setState(() {
        _loading = false;
        _bearing = bearing;
        _declination = field.declination;
        _reliability = field.compassReliability;
      });
      _subscription = widget.compassService.readings.listen(
        _onReading,
        onError: (_) => _markCompassUnavailable(),
      );
    } on DeviceLocationException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _locationFailure = error.failure;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _locationFailure = LocationFailure.unavailable;
      });
    }
  }

  void _onReading(QiblaCompassReading reading) {
    if (!mounted) return;
    final heading = reading.heading;
    if (heading == null) {
      _markCompassUnavailable();
      return;
    }
    if (!heading.isFinite) return;
    final bearing = _bearing;
    final declination = _declination;
    if (bearing == null || declination == null) return;

    final rawAccuracy = reading.accuracy;
    final accuracy =
        rawAccuracy != null && rawAccuracy.isFinite && rawAccuracy >= 0
        ? rawAccuracy
        : null;
    final trueHeading = widget.compassService.headingIsTrueNorth
        ? normalizeDegrees(heading)
        : trueHeadingFromMagnetic(heading, declination);
    final smoothedHeading = _headingFilter.add(
      degrees: trueHeading,
      accuracy: accuracy,
    );
    final targetAngle = qiblaNeedleAngle(
      trueHeading: smoothedHeading,
      qiblaBearing: bearing,
    );
    final offset = qiblaOffset(
      trueHeading: smoothedHeading,
      qiblaBearing: bearing,
    );

    setState(() {
      if (!_headingReady) {
        _needleAngle = targetAngle;
        _headingReady = true;
      } else {
        _needleAngle += signedAngleDifference(
          targetAngle,
          normalizeDegrees(_needleAngle),
        );
      }
      _qiblaOffset = offset;
      _accuracy = accuracy;
      _needsCalibration = reading.needsCalibration;
      _aligned = isQiblaAligned(
        qiblaOffsetDegrees: offset,
        wasAligned: _aligned,
        compassReliable: _reliability != CompassReliability.unreliable,
        accuracyDegrees: accuracy,
      );
    });
  }

  void _markCompassUnavailable() {
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) unawaited(subscription.cancel());
    if (!mounted) return;
    setState(() {
      _loading = false;
      _compassUnavailable = true;
    });
  }

  Future<void> _openSettingsAndRetry(
    Future<void> Function() openSettings,
  ) async {
    try {
      await openSettings();
    } catch (_) {
      // The settings screen may be unavailable; still retry the load.
    }
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('القبلة')),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return _LoadingView(message: 'جارٍ تحديد موقعك واتجاه القبلة...');
    }
    final locationFailure = _locationFailure;
    if (locationFailure != null) {
      return _failureView(context, locationFailure);
    }
    if (_compassUnavailable) {
      return const StatusView(
        icon: Icons.explore_off_outlined,
        title: 'البوصلة غير متاحة',
        message: 'يحتاج هذا الجهاز إلى بوصلة مغناطيسية لتحديد الاتجاه.',
      );
    }
    final bearing = _bearing;
    if (bearing == null || !_headingReady) {
      return const _LoadingView(message: 'جارٍ قراءة البوصلة...');
    }
    return _compassView(context, bearing);
  }

  Widget _failureView(BuildContext context, LocationFailure failure) {
    return switch (failure) {
      LocationFailure.serviceDisabled => StatusView(
        icon: Icons.location_off_outlined,
        title: 'خدمات الموقع غير مفعّلة',
        message: 'فعّل خدمات الموقع من إعدادات الجهاز ثم أعد المحاولة.',
        actionLabel: 'فتح إعدادات الموقع',
        actionIcon: Icons.settings_outlined,
        onAction: () {
          _openSettingsAndRetry(widget.locationService.openLocationSettings);
        },
      ),
      LocationFailure.permissionDenied => StatusView(
        icon: Icons.my_location_rounded,
        title: 'لم يُمنح إذن الموقع',
        message: 'نحتاج إذن الموقع لحساب اتجاه القبلة من مكانك دون حفظه.',
        actionLabel: 'إعادة المحاولة',
        onAction: _load,
      ),
      LocationFailure.permissionDeniedForever => StatusView(
        icon: Icons.location_disabled_rounded,
        title: 'إذن الموقع مرفوض نهائيًا',
        message: 'افتح إعدادات التطبيق ومنح إذن الموقع ثم أعد المحاولة.',
        actionLabel: 'فتح إعدادات التطبيق',
        actionIcon: Icons.settings_outlined,
        onAction: () {
          _openSettingsAndRetry(widget.locationService.openAppSettings);
        },
      ),
      LocationFailure.unavailable => StatusView(
        icon: Icons.location_searching_rounded,
        title: 'تعذّر تحديد موقعك',
        message: 'تحقق من تشغيل GPS وتوفر الإشارة ثم حاول مرة أخرى.',
        actionLabel: 'إعادة المحاولة',
        onAction: _load,
      ),
    };
  }

  Widget _compassView(BuildContext context, double bearing) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final reliability = _reliability;
    final aligned = _aligned;
    final accuracy = _accuracy;
    final poorAccuracy =
        accuracy != null && accuracy > qiblaAlignmentAccuracyLimitDegrees;
    final unreliable = reliability == CompassReliability.unreliable;
    final direction = _qiblaOffset >= 0 ? 'إلى اليمين' : 'إلى اليسار';
    final offsetText =
        'القبلة على بعد ${_qiblaOffset.abs().round()}° $direction';
    final instruction = aligned
        ? 'أنت تواجه القبلة'
        : unreliable
        ? 'تعذّر الاعتماد على البوصلة هنا؛ استخدم الاتجاه الرقمي من الشمال'
        : poorAccuracy && _qiblaOffset.abs() <= qiblaAlignmentEnterDegrees
        ? 'البوصلة تشير نحو القبلة، لكن دقتها منخفضة'
        : 'أدر الهاتف ${_qiblaOffset.abs().round()}° $direction';

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0.0, constraints.maxHeight - 44),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (reliability != null &&
                    reliability != CompassReliability.reliable) ...[
                  _ReliabilityWarning(reliability: reliability),
                  const SizedBox(height: 14),
                ],
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'اتجاه القبلة من الشمال',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${bearing.round() % 360}°',
                        key: const Key('qibla_bearing'),
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                QiblaCompassDial(
                  turns: _needleAngle / 360,
                  semanticValue: aligned
                      ? 'أنت تواجه القبلة'
                      : unreliable
                      ? 'البوصلة غير موثوقة؛ $offsetText'
                      : offsetText,
                ),
                const SizedBox(height: 10),
                _AccuracyCaption(accuracy: accuracy),
                const SizedBox(height: 14),
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: aligned
                        ? colorScheme.primary
                        : colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        aligned
                            ? Icons.check_circle_rounded
                            : Icons.explore_outlined,
                        color: aligned
                            ? colorScheme.onPrimary
                            : colorScheme.primary,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          instruction,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: aligned
                                ? colorScheme.onPrimary
                                : colorScheme.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_needsCalibration) ...[
                  const SizedBox(height: 14),
                  Container(
                    key: const Key('qibla_calibration_hint'),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: colorScheme.primary.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.screen_rotation_alt_rounded,
                          color: colorScheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'حرّك الهاتف على شكل 8 لمعايرة البوصلة.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AccuracyCaption extends StatelessWidget {
  const _AccuracyCaption({required this.accuracy});

  final double? accuracy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final acc = accuracy;
    final poor = acc != null && acc > qiblaAlignmentAccuracyLimitDegrees;
    final text = acc == null
        ? 'دقة البوصلة: غير معروفة'
        : poor
        ? 'دقة البوصلة منخفضة: ±${acc.ceil()}°'
        : 'دقة البوصلة التقريبية: ±${acc.ceil()}°';
    return Text(
      text,
      key: const Key('qibla_accuracy'),
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: poor ? colorScheme.error : colorScheme.onSurfaceVariant,
        fontWeight: poor ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}

class _ReliabilityWarning extends StatelessWidget {
  const _ReliabilityWarning({required this.reliability});

  final CompassReliability reliability;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final message = reliability == CompassReliability.unreliable
        ? 'البوصلة غير موثوقة في هذه المنطقة القريبة من القطب.'
        : 'إشارة البوصلة ضعيفة هنا؛ قد يتأثر الاتجاه بالمعادن القريبة.';
    return Container(
      key: const Key('qibla_reliability_warning'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: colorScheme.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onErrorContainer,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 18),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
