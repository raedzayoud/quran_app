import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/location/device_location_service.dart';
import '../prayer_times_controller.dart';
import '../widgets/prayer_notice_banner.dart';
import '../../data/tunisia_cities.dart';
import '../../domain/entities/prayer_time.dart';

class PrayerTimesSettingsScreen extends StatefulWidget {
  const PrayerTimesSettingsScreen({super.key, required this.controller});

  final PrayerTimesController controller;

  @override
  State<PrayerTimesSettingsScreen> createState() =>
      _PrayerTimesSettingsScreenState();
}

class _PrayerTimesSettingsScreenState
    extends State<PrayerTimesSettingsScreen> {
  PrayerTimesController get _controller => widget.controller;

  bool _locating = false;
  LocationFailure? _locationFailure;

  @override
  void initState() {
    super.initState();
    unawaited(_controller.initialize());
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _locating = true;
      _locationFailure = null;
    });
    final failure = await _controller.useCurrentLocation();
    if (!mounted) return;
    setState(() {
      _locating = false;
      _locationFailure = failure;
    });
  }

  Future<void> _openLocationSettings() async {
    await _controller.openLocationSettings();
  }

  Future<void> _openAppSettings() async {
    await _controller.openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات مواقيت الصلاة')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => _buildBody(context),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);
    final settings = _controller.settings;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        PrayerNoticeBanner(controller: _controller),
        _Section(
          title: 'الموقع',
          subtitle: 'يُستخدم الموقع لحساب المواقيت دون إرساله إلى أي جهة.',
          child: Column(
            children: [
              Material(
                color: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            settings.locationMode ==
                                    PrayerLocationMode.automatic
                                ? Icons.my_location_rounded
                                : Icons.location_on_outlined,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              settings.locationLabel,
                              key: const ValueKey('prayer_location_label'),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        key: const ValueKey('use_current_location'),
                        onPressed: _locating ? null : _useCurrentLocation,
                        icon: _locating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.my_location_rounded, size: 18),
                        label: Text(
                          _locating
                              ? 'جارٍ تحديد الموقع...'
                              : 'استخدام موقعي الحالي',
                        ),
                      ),
                      if (_locationFailure != null) ...[
                        const SizedBox(height: 10),
                        _LocationFailureBox(
                          failure: _locationFailure!,
                          onRetry: _useCurrentLocation,
                          onOpenLocationSettings: _openLocationSettings,
                          onOpenAppSettings: _openAppSettings,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey('prayer_city_${settings.cityId}'),
                initialValue: findTunisiaCity(settings.cityId)?.id ?? 'tunis',
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'اختيار مدينة يدويًا',
                  prefixIcon: Icon(Icons.location_city_outlined),
                ),
                items: [
                  for (final city in tunisiaCities)
                    DropdownMenuItem(value: city.id, child: Text(city.name)),
                ],
                onChanged: (id) {
                  final city = findTunisiaCity(id ?? '');
                  if (city != null) {
                    unawaited(_controller.selectCity(city));
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _Section(
          title: 'طريقة الحساب',
          subtitle: 'الافتراضي هو طريقة وزارة الشؤون الدينية التونسية.',
          child: DropdownButtonFormField<PrayerCalculationMethod>(
            key: ValueKey('prayer_method_${settings.method.name}'),
            initialValue: settings.method,
            isExpanded: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.calculate_outlined),
            ),
            items: [
              for (final method in PrayerCalculationMethod.values)
                DropdownMenuItem(
                  value: method,
                  child: Text(method.arabicLabel),
                ),
            ],
            onChanged: (method) {
              if (method != null) unawaited(_controller.setMethod(method));
            },
          ),
        ),
        const SizedBox(height: 22),
        _Section(
          title: 'إشعارات الصلاة',
          subtitle: 'إشعار قصير عند دخول الوقت، والأذان الكامل داخل التطبيق عند فتحه.',
          child: Column(
            children: [
              _SwitchContainer(
                child: SwitchListTile(
                  key: const ValueKey('prayer_notifications_switch'),
                  contentPadding: const EdgeInsetsDirectional.fromSTEB(
                    16,
                    4,
                    12,
                    4,
                  ),
                  secondary: Icon(
                    Icons.notifications_active_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    'تفعيل إشعارات الصلاة',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  value: settings.notificationsEnabled,
                  onChanged: (enabled) {
                    unawaited(_controller.setNotificationsEnabled(enabled));
                  },
                ),
              ),
              const SizedBox(height: 12),
              _SwitchContainer(
                child: Column(
                  children: [
                    for (final prayer in PrayerName.obligatory) ...[
                      SwitchListTile(
                        key: ValueKey('prayer_toggle_${prayer.name}'),
                        contentPadding: const EdgeInsetsDirectional.fromSTEB(
                          16,
                          0,
                          12,
                          0,
                        ),
                        title: Text(prayer.arabicLabel),
                        value: settings.isNotificationEnabled(prayer),
                        onChanged: (enabled) {
                          unawaited(
                            _controller.setPrayerNotification(prayer, enabled),
                          );
                        },
                      ),
                      if (prayer != PrayerName.isha)
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: theme.colorScheme.outlineVariant,
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _SwitchContainer(
                child: SwitchListTile(
                  key: const ValueKey('pre_prayer_reminder_switch'),
                  contentPadding: const EdgeInsetsDirectional.fromSTEB(
                    16,
                    4,
                    12,
                    4,
                  ),
                  secondary: Icon(
                    Icons.alarm_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    'تذكير قبل الصلاة',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text('قبل الموعد بعشر دقائق.'),
                  value: settings.prePrayerReminderEnabled,
                  onChanged: (enabled) {
                    unawaited(_controller.setPrePrayerReminder(enabled));
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            'الحساب يتم محليًا على الجهاز · يعمل دون اتصال',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, this.subtitle, required this.child});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
        child,
      ],
    );
  }
}

class _SwitchContainer extends StatelessWidget {
  const _SwitchContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _LocationFailureBox extends StatelessWidget {
  const _LocationFailureBox({
    required this.failure,
    required this.onRetry,
    required this.onOpenLocationSettings,
    required this.onOpenAppSettings,
  });

  final LocationFailure failure;
  final VoidCallback onRetry;
  final VoidCallback onOpenLocationSettings;
  final VoidCallback onOpenAppSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final (message, actionLabel, action) = switch (failure) {
      LocationFailure.serviceDisabled => (
        'خدمات الموقع غير مفعّلة. فعّل GPS ثم أعد المحاولة.',
        'فتح إعدادات الموقع',
        onOpenLocationSettings,
      ),
      LocationFailure.permissionDenied => (
        'لم يُمنح إذن الموقع. سنحتاجه لتحديد مدينتك تلقائيًا.',
        'إعادة المحاولة',
        onRetry,
      ),
      LocationFailure.permissionDeniedForever => (
        'إذن الموقع مرفوض نهائيًا. افتح إعدادات التطبيق ومنح الإذن.',
        'فتح إعدادات التطبيق',
        onOpenAppSettings,
      ),
      LocationFailure.unavailable => (
        'تعذّر تحديد موقعك. تحقق من توفر الإشارة ثم أعد المحاولة.',
        'إعادة المحاولة',
        onRetry,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onErrorContainer,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: action,
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.onErrorContainer,
              ),
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}
