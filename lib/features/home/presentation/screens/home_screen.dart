import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/app_dependencies.dart';
import '../../../athkar/presentation/screens/athkar_categories_screen.dart';
import '../../../bookmarks/presentation/screens/library_screen.dart';
import '../../../prayer_times/presentation/prayer_times_controller.dart';
import '../../../prayer_times/presentation/screens/prayer_times_screen.dart';
import '../../../qibla/presentation/screens/qibla_screen.dart';
import '../../../quran/presentation/models/reader_target.dart';
import '../../../quran/presentation/screens/reader_screen.dart';
import '../../../settings/domain/entities/reader_preferences.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../tasbih/presentation/screens/tasbih_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.dependencies,
    required this.preferences,
    required this.initialPage,
    required this.onPreferencesChanged,
    this.prayerController,
  });

  final AppDependencies dependencies;
  final ReaderPreferences preferences;
  final int initialPage;
  final Future<void> Function(ReaderPreferences) onPreferencesChanged;
  final PrayerTimesController? prayerController;

  Future<void> _openReader(BuildContext context, {ReaderTarget? target}) async {
    var page = target?.page ?? initialPage;
    if (target == null) {
      try {
        page =
            await dependencies.readingProgressRepository.loadLastPage() ??
            initialPage;
      } catch (_) {
        page = initialPage;
      }
    }
    if (!context.mounted) return;

    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          dependencies: dependencies,
          preferences: preferences,
          initialPage: page,
          initialHighlight: target?.highlight,
          onPreferencesChanged: onPreferencesChanged,
        ),
      ),
    );
  }

  Future<void> _openLibrary(BuildContext context) async {
    final target = await Navigator.of(context).push<ReaderTarget>(
      MaterialPageRoute(
        builder: (_) => LibraryScreen(
          quranRepository: dependencies.quranRepository,
          bookmarksRepository: dependencies.bookmarksRepository,
          notesRepository: dependencies.notesRepository,
        ),
      ),
    );
    if (target == null || !context.mounted) return;
    await _openReader(context, target: target);
  }

  void _openTasbih(BuildContext context) {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const TasbihScreen()));
  }

  void _openQibla(BuildContext context) {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const QiblaScreen()));
  }

  void _openPrayerTimes(BuildContext context) {
    final controller = prayerController;
    if (controller == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PrayerTimesScreen(controller: controller),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          preferences: preferences,
          onSave: onPreferencesChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontal = constraints.maxWidth > 640
                ? (constraints.maxWidth - 600) / 2
                : 20.0;
            return ListView(
              padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 32),
              children: [
                const _HomeHeader(),
                const SizedBox(height: 22),
                _ContinueReadingCard(onTap: () => _openReader(context)),
                if (prayerController != null) ...[
                  const SizedBox(height: 14),
                  _HomeFeatureRow(
                    first: _HomeFeatureCard(
                      icon: Icons.schedule_rounded,
                      title: 'مواقيت الصلاة',
                      subtitle: 'الأوقات والأذان دون اتصال',
                      onTap: () => _openPrayerTimes(context),
                    ),
                  ),
                ],
                const SizedBox(height: 26),
                const _SectionHeading(),
                const SizedBox(height: 12),
                _HomeFeatureRow(
                  first: _HomeFeatureCard(
                    icon: Icons.menu_book_rounded,
                    title: 'المصحف',
                    subtitle: 'تابع قراءتك من حيث توقفت',
                    onTap: () => _openReader(context),
                  ),
                  second: _HomeFeatureCard(
                    icon: Icons.auto_stories_outlined,
                    title: 'الأذكار',
                    subtitle: 'أذكار وأدعية يومية',
                    onTap: () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => AthkarCategoriesScreen(
                            repository: dependencies.athkarRepository,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                _HomeFeatureRow(
                  first: _HomeFeatureCard(
                    icon: Icons.explore_outlined,
                    title: 'القبلة',
                    subtitle: 'اتجاه الكعبة من موقعك',
                    onTap: () => _openQibla(context),
                  ),
                  second: _HomeFeatureCard(
                    icon: Icons.touch_app_outlined,
                    title: 'التسبيح',
                    subtitle: 'عداد تسبيح وأذكار',
                    onTap: () => _openTasbih(context),
                  ),
                ),
                const SizedBox(height: 12),
                _HomeFeatureRow(
                  first: _HomeFeatureCard(
                    icon: Icons.bookmarks_outlined,
                    title: 'المحفوظات',
                    subtitle: 'العلامات والملاحظات',
                    onTap: () => _openLibrary(context),
                  ),
                  second: _HomeFeatureCard(
                    icon: Icons.tune_rounded,
                    title: 'الإعدادات',
                    subtitle: 'سمة القراءة والعرض',
                    onTap: () => _openSettings(context),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.22),
            ),
          ),
          child: Icon(Icons.menu_book_rounded, color: colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'الرئيسية',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'مصحفك بين يديك',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContinueReadingCard extends StatelessWidget {
  const _ContinueReadingCard({required this.onTap});

  final VoidCallback onTap;

  static const _gradientStart = Color(0xFF725026);
  static const _gradientEnd = Color(0xFF3E2A12);
  static const _foreground = Color(0xFFFFF7E8);
  static const _gold = Color(0xFFE4BE7A);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(24);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [_gradientStart, _gradientEnd],
        ),
        boxShadow: [
          BoxShadow(
            color: _gradientEnd.withValues(alpha: 0.24),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                const Positioned(
                  left: -46,
                  top: -54,
                  child: SizedBox(
                    width: 210,
                    height: 210,
                    child: CustomPaint(
                      painter: _GeometricPatternPainter(
                        color: _gold,
                        opacity: 0.16,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _foreground.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _gold.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_stories_outlined,
                              size: 14,
                              color: _gold,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'قراءة دون اتصال',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: _foreground,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'متابعة القراءة',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: _foreground,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '﴿وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا﴾',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: _foreground.withValues(alpha: 0.84),
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: _gold,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'افتح المصحف',
                              style: TextStyle(
                                color: Color(0xFF2E1F0C),
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.chevron_left_rounded,
                              size: 18,
                              color: Color(0xFF2E1F0C),
                              textDirection: TextDirection.ltr,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'الأقسام',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _HomeFeatureRow extends StatelessWidget {
  const _HomeFeatureRow({required this.first, this.second});

  final Widget first;
  final Widget? second;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: first),
          if (second != null) ...[
            const SizedBox(width: 12),
            Expanded(child: second!),
          ],
        ],
      ),
    );
  }
}

class _HomeFeatureCard extends StatelessWidget {
  const _HomeFeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Material(
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: colorScheme.primary, size: 22),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_left_rounded,
                    size: 20,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GeometricPatternPainter extends CustomPainter {
  const _GeometricPatternPainter({required this.color, required this.opacity});

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center, radius * 0.58, paint);

    for (final turn in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final angle = turn + i * math.pi / 2 - math.pi / 2;
        final point = Offset(
          center.dx + math.cos(angle) * radius * 0.82,
          center.dy + math.sin(angle) * radius * 0.82,
        );
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GeometricPatternPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.opacity != opacity;
  }
}
