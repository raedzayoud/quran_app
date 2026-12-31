import 'dart:async';

import 'package:flutter/material.dart';

import '../features/home/presentation/screens/home_screen.dart';
import '../features/settings/domain/entities/reader_preferences.dart';
import '../features/welcome/presentation/screens/welcome_screen.dart';
import 'app_dependencies.dart';
import 'app_locale.dart';
import 'theme/reader_palette.dart';

class QuranApp extends StatefulWidget {
  const QuranApp({
    super.key,
    required this.dependencies,
    required this.initialPreferences,
    required this.initialPage,
    this.showWelcome = false,
  });

  final AppDependencies dependencies;
  final ReaderPreferences initialPreferences;
  final int initialPage;
  final bool showWelcome;

  @override
  State<QuranApp> createState() => _QuranAppState();
}

class _QuranAppState extends State<QuranApp> {
  late ReaderPreferences _preferences;
  late bool _showWelcome;

  @override
  void initState() {
    super.initState();
    _preferences = widget.initialPreferences;
    _showWelcome = widget.showWelcome;
  }

  @override
  void dispose() {
    unawaited(
      widget.dependencies.dispose().catchError((
        Object error,
        StackTrace stack,
      ) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'QuranApp',
          ),
        );
      }),
    );
    super.dispose();
  }

  Future<void> _applyPreferences(ReaderPreferences next) async {
    final previous = _preferences;
    setState(() {
      _preferences = next;
    });
    try {
      await widget.dependencies.settingsRepository.save(next);
    } catch (_) {
      if (mounted) {
        setState(() {
          _preferences = previous;
        });
      }
      rethrow;
    }
  }

  Future<void> _finishWelcome() async {
    setState(() {
      _showWelcome = false;
    });
    try {
      await widget.dependencies.settingsRepository.markWelcomeSeen();
    } catch (_) {
      // The reader stays usable; the welcome page will return on next launch.
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تَدَبُّر',
      debugShowCheckedModeBanner: false,
      locale: appLocale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      theme: buildAppTheme(_preferences.theme),
      home: _showWelcome
          ? WelcomeScreen(onContinue: _finishWelcome)
          : HomeScreen(
              dependencies: widget.dependencies,
              preferences: _preferences,
              initialPage: widget.initialPage,
              onPreferencesChanged: _applyPreferences,
            ),
    );
  }
}
