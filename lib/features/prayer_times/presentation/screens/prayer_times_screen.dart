import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../shared/widgets/status_view.dart';
import '../prayer_time_format.dart';
import '../prayer_times_controller.dart';
import '../../domain/entities/prayer_time.dart';
import 'prayer_times_settings_screen.dart';
import '../widgets/prayer_notice_banner.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key, required this.controller});

  final PrayerTimesController controller;

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  PrayerTimesController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    unawaited(_controller.initialize());
  }

  void _openSettings() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PrayerTimesSettingsScreen(controller: _controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مواقيت الصلاة'),
        actions: [
          IconButton(
            key: const ValueKey('prayer_settings_button'),
            tooltip: 'إعدادات مواقيت الصلاة',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => _buildBody(context),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_controller.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final loadError = _controller.loadError;
    if (loadError != null && _controller.today == null) {
      return StatusView(
        icon: Icons.access_time_filled_outlined,
        title: 'تعذر حساب مواقيت الصلاة',
        message: loadError,
        actionLabel: 'إعادة المحاولة',
        onAction: () => unawaited(_controller.retry()),
      );
    }
    final today = _controller.today;
    final status = _controller.status;
    if (today == null || status == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final nextIsTomorrow =
        prayerCivilDate(
          status.nextPrayerTime,
          tunisiaTime: _controller.usesTunisiaTime,
        ) !=
        today.civilDate;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        PrayerNoticeBanner(controller: _controller),
        _LocationBar(
          label: _controller.settings.locationLabel,
          automatic:
              _controller.settings.locationMode == PrayerLocationMode.automatic,
          onTap: _openSettings,
        ),
        const SizedBox(height: 12),
        _NextPrayerCard(
          status: status,
          remaining: _controller.remaining,
          tunisiaTime: _controller.usesTunisiaTime,
          tomorrow: nextIsTomorrow,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                'مواقيت اليوم',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'الصلاة الحالية: ${status.currentPrayer.arabicLabel}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final prayer in PrayerName.values) ...[
          _PrayerRow(
            prayer: prayer,
            time: today.timeOf(prayer),
            tunisiaTime: _controller.usesTunisiaTime,
            current: prayer == status.currentPrayer,
            next: !nextIsTomorrow && prayer == status.nextPrayer,
          ),
          if (prayer != PrayerName.values.last) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _LocationBar extends StatelessWidget {
  const _LocationBar({
    required this.label,
    required this.automatic,
    required this.onTap,
  });

  final String label;
  final bool automatic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                automatic
                    ? Icons.my_location_rounded
                    : Icons.location_on_outlined,
                size: 20,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                'تغيير',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextPrayerCard extends StatelessWidget {
  const _NextPrayerCard({
    required this.status,
    required this.remaining,
    required this.tunisiaTime,
    required this.tomorrow,
  });

  final PrayerStatus status;
  final Duration remaining;
  final bool tunisiaTime;
  final bool tomorrow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final foreground = colorScheme.onPrimary;
    return Container(
      key: const ValueKey('next_prayer_card'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            colorScheme.primary,
            Color.lerp(colorScheme.primary, Colors.black, 0.34)!,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الصلاة القادمة',
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground.withValues(alpha: 0.82),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  tomorrow
                      ? 'غدًا • ${status.nextPrayer.arabicLabel}'
                      : status.nextPrayer.arabicLabel,
                  key: const ValueKey('next_prayer_name'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                formatPrayerTime(
                  status.nextPrayerTime,
                  tunisiaTime: tunisiaTime,
                ),
                key: const ValueKey('next_prayer_time'),
                textDirection: TextDirection.ltr,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: foreground.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.hourglass_bottom_rounded,
                  size: 18,
                  color: foreground,
                ),
                const SizedBox(width: 8),
                Text(
                  'الوقت المتبقي',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: foreground.withValues(alpha: 0.85),
                  ),
                ),
                const Spacer(),
                Text(
                  formatPrayerCountdown(remaining),
                  key: const ValueKey('prayer_countdown'),
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.time,
    required this.tunisiaTime,
    required this.current,
    required this.next,
  });

  final PrayerName prayer;
  final DateTime time;
  final bool tunisiaTime;
  final bool current;
  final bool next;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final formattedTime = formatPrayerTime(time, tunisiaTime: tunisiaTime);
    final labels = [
      prayer.arabicLabel,
      if (current) 'الصلاة الحالية' else if (next) 'الصلاة القادمة',
      formattedTime,
    ];
    return Semantics(
      label: labels.join(' '),
      selected: current,
      child: Container(
        key: ValueKey('prayer_row_${prayer.name}'),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: current
              ? colorScheme.primary.withValues(alpha: 0.12)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: current ? colorScheme.primary : colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Icon(
              current
                  ? Icons.radio_button_checked_rounded
                  : next
                  ? Icons.radio_button_unchecked_rounded
                  : prayer == PrayerName.sunrise
                  ? Icons.wb_twilight_outlined
                  : Icons.circle_outlined,
              size: 20,
              color: current || next
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
            ),
            const SizedBox(width: 10),
            Text(
              prayer.arabicLabel,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: current ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            if (current) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'الحالية',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            const Spacer(),
            Text(
              formattedTime,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: current ? FontWeight.w800 : FontWeight.w600,
                color: current ? colorScheme.primary : colorScheme.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
