import 'package:flutter/material.dart';
import 'package:quran_mushaf/quran_mushaf.dart';

import 'app.dart';
import 'app_dependencies.dart';
import 'app_locale.dart';
import 'license_registry.dart';
import 'theme/reader_palette.dart';
import '../features/settings/domain/entities/reader_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const QuranBootstrap());
}

class QuranBootstrap extends StatefulWidget {
  const QuranBootstrap({super.key});

  @override
  State<QuranBootstrap> createState() => _QuranBootstrapState();
}

class _BootstrapData {
  const _BootstrapData({
    required this.dependencies,
    required this.preferences,
    required this.initialPage,
    required this.showWelcome,
  });

  final AppDependencies dependencies;
  final ReaderPreferences preferences;
  final int initialPage;
  final bool showWelcome;
}

class _QuranBootstrapState extends State<QuranBootstrap> {
  late Future<_BootstrapData> _bootstrap;

  @override
  void initState() {
    super.initState();
    _bootstrap = _load();
  }

  Future<_BootstrapData> _load() async {
    final dependencies = await AppDependencies.create();
    try {
      registerAppLicenses();
      final preferences = await dependencies.settingsRepository.load();
      final showWelcome = !await dependencies.settingsRepository
          .hasSeenWelcome();
      final lastPage = await dependencies.readingProgressRepository
          .loadLastPage();
      final initialPage = lastPage == null
          ? 1
          : lastPage.clamp(1, MadinaPageData.totalPages).toInt();
      return _BootstrapData(
        dependencies: dependencies,
        preferences: preferences,
        initialPage: initialPage,
        showWelcome: showWelcome,
      );
    } catch (_) {
      await dependencies.dispose();
      rethrow;
    }
  }

  void _retry() {
    setState(() {
      _bootstrap = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_BootstrapData>(
      future: _bootstrap,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final data = snapshot.requireData;
          return QuranApp(
            dependencies: data.dependencies,
            initialPreferences: data.preferences,
            initialPage: data.initialPage,
            showWelcome: data.showWelcome,
          );
        }

        final theme = buildAppTheme(ReaderThemeChoice.sepia);
        if (snapshot.hasError) {
          return MaterialApp(
            title: 'تَدَبُّر',
            debugShowCheckedModeBanner: false,
            locale: appLocale,
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            theme: theme,
            home: _BootstrapErrorView(onRetry: _retry),
          );
        }

        return MaterialApp(
          title: 'تَدَبُّر',
          debugShowCheckedModeBanner: false,
          locale: appLocale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          theme: theme,
          home: const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        );
      },
    );
  }
}

class _BootstrapErrorView extends StatelessWidget {
  const _BootstrapErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'تعذر فتح مكتبة المصحف دون اتصال',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'تأكد من توفر مساحة تخزين كافية على الجهاز، ثم حاول مرة أخرى.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
