import 'package:flutter/material.dart';

import '../prayer_times_controller.dart';

class PrayerNoticeBanner extends StatelessWidget {
  const PrayerNoticeBanner({super.key, required this.controller});

  final PrayerTimesController controller;

  @override
  Widget build(BuildContext context) {
    final notice = controller.notice;
    if (notice == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          decoration: BoxDecoration(
            color: colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: colorScheme.onErrorContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  notice,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onErrorContainer,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'إغلاق التنبيه',
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                color: colorScheme.onErrorContainer,
                icon: const Icon(Icons.close_rounded),
                onPressed: controller.clearNotice,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
