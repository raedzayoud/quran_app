import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/reader_palette.dart';
import '../../domain/entities/reader_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.preferences,
    required this.onSave,
  });

  final ReaderPreferences preferences;
  final Future<void> Function(ReaderPreferences preferences) onSave;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ReaderPreferences _preferences;
  late ReaderPreferences _savedPreferences;
  bool _saving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _preferences = widget.preferences;
    _savedPreferences = widget.preferences;
  }

  void _apply(ReaderPreferences next) {
    if (next == _preferences) return;
    setState(() {
      _preferences = next;
      _errorMessage = null;
    });
    unawaited(_flushSave());
  }

  Future<void> _flushSave() async {
    if (_saving) return;
    setState(() {
      _saving = true;
    });

    while (mounted) {
      final target = _preferences;
      if (target == _savedPreferences) {
        setState(() {
          _saving = false;
        });
        return;
      }

      try {
        await widget.onSave(target);
        _savedPreferences = target;
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _preferences = _savedPreferences;
          _saving = false;
          _errorMessage = 'تعذر حفظ الإعدادات. تمت استعادة اختياراتك السابقة.';
        });
        return;
      }

      if (!mounted) return;
      if (_preferences == target) {
        setState(() {
          _saving = false;
        });
        return;
      }
    }
  }

  void _onThemeChanged(ReaderThemeChoice choice) {
    _apply(_preferences.copyWith(theme: choice));
  }

  void _onEditionChanged(MushafEdition edition) {
    _apply(_preferences.copyWith(edition: edition));
  }

  void _onTajweedChanged(bool enabled) {
    _apply(_preferences.copyWith(tajweedEnabled: enabled));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final errorMessage = _errorMessage;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          if (errorMessage != null) ...[
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 20,
                      color: colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        errorMessage,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onErrorContainer,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],
          _Section(
            title: 'سمة القراءة',
            subtitle: 'اختر ألوان الورق والحبر للقارئ.',
            child: Row(
              spacing: 8,
              children: [
                for (final choice in ReaderThemeChoice.values)
                  Expanded(
                    child: _ThemeChoiceCard(
                      key: ValueKey('theme_${choice.name}'),
                      choice: choice,
                      selected: _preferences.theme == choice,
                      onTap: () => _onThemeChanged(choice),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _Section(
            title: 'طبعة المصحف',
            subtitle: 'الرسم العثماني المستخدم في جميع الصفحات.',
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<MushafEdition>(
                expandedInsets: EdgeInsets.zero,
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: MushafEdition.classic,
                    label: Text('طبعة 1405هـ'),
                  ),
                  ButtonSegment(
                    value: MushafEdition.modern,
                    label: Text('طبعة 1421هـ'),
                  ),
                ],
                selected: {_preferences.edition},
                onSelectionChanged: (selection) {
                  if (selection.isEmpty) return;
                  _onEditionChanged(selection.first);
                },
                style: SegmentedButton.styleFrom(
                  foregroundColor: colorScheme.onSurfaceVariant,
                  selectedForegroundColor: colorScheme.primary,
                  selectedBackgroundColor: colorScheme.primary.withValues(
                    alpha: 0.13,
                  ),
                  side: BorderSide(
                    color: colorScheme.onSurface.withValues(alpha: 0.14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          _Section(
            title: 'التجويد',
            subtitle: 'حروف ملونة وفق أحكام التلاوة.',
            child: Material(
              color: colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: colorScheme.onSurface.withValues(alpha: 0.09),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                contentPadding: const EdgeInsetsDirectional.fromSTEB(
                  16,
                  4,
                  12,
                  4,
                ),
                secondary: Icon(
                  Icons.palette_outlined,
                  color: colorScheme.primary,
                ),
                title: Text(
                  'ألوان التجويد',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: const Text('تنطبق على طبعتي المصحف.'),
                value: _preferences.tajweedEnabled,
                onChanged: _onTajweedChanged,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'يعمل دون اتصال بالكامل · بلا أي اتصال بالشبكة',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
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
    final subtitle = this.subtitle;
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
                  subtitle,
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

class _ThemeChoiceCard extends StatelessWidget {
  const _ThemeChoiceCard({
    super.key,
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final ReaderThemeChoice choice;
  final bool selected;
  final VoidCallback onTap;

  String get _label => switch (choice) {
    ReaderThemeChoice.light => 'فاتح',
    ReaderThemeChoice.sepia => 'دافئ',
    ReaderThemeChoice.dark => 'داكن',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final palette = ReaderPalette.fromChoice(choice);

    return Semantics(
      button: true,
      selected: selected,
      label: 'سمة $_label',
      child: Material(
        color: selected
            ? colorScheme.primary.withValues(alpha: 0.08)
            : colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.10),
            width: selected ? 1.6 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 84,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.canvas,
                    border: Border.all(
                      color: palette.ink.withValues(alpha: 0.20),
                    ),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: 17,
                          color: palette.accent,
                        )
                      : null,
                ),
                const SizedBox(height: 8),
                Text(
                  _label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? colorScheme.primary
                        : colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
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
