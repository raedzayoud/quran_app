import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/arabic_digits.dart';

const _tasbihPhrases = [
  'سبحان الله',
  'الحمد لله',
  'الله أكبر',
  'لا إله إلا الله',
  'أستغفر الله',
  'لا حول ولا قوة إلا بالله',
  'سبحان الله وبحمده',
  'سبحان الله العظيم',
];

const _tasbihTargets = [33, 99, 100];

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  int _selectedPhrase = 0;
  int _count = 0;
  int _target = 33;

  bool get _targetReached => _count >= _target;

  double get _progress => (_count / _target).clamp(0.0, 1.0);

  void _increment() {
    final reachedTarget = _count + 1 == _target;
    setState(() {
      _count++;
    });
    unawaited(
      reachedTarget
          ? HapticFeedback.mediumImpact()
          : HapticFeedback.lightImpact(),
    );
  }

  void _selectPhrase(int index) {
    if (index == _selectedPhrase) return;
    setState(() {
      _selectedPhrase = index;
      _count = 0;
    });
  }

  void _selectTarget(int target) {
    if (target == _target) return;
    setState(() {
      _target = target;
    });
  }

  void _reset() {
    if (_count == 0) return;
    setState(() {
      _count = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final phrase = _tasbihPhrases[_selectedPhrase];

    return Scaffold(
      appBar: AppBar(title: const Text('التسبيح')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Text(
              'اختر الذكر',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _tasbihPhrases.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return ChoiceChip(
                    key: ValueKey('tasbih_phrase_$index'),
                    label: Text(_tasbihPhrases[index]),
                    selected: index == _selectedPhrase,
                    showCheckmark: false,
                    onSelected: (_) => _selectPhrase(index),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Text(
              phrase,
              key: const Key('tasbih_selected_phrase'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.6,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'اضغط الدائرة لعدّ التسبيح',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Semantics(
                button: true,
                label:
                    'عداد التسبيح، ${toArabicIndicDigits(_count)} من ${toArabicIndicDigits(_target)}',
                hint: 'اضغط لزيادة العداد',
                child: Material(
                  color: colorScheme.primary.withValues(alpha: 0.08),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const Key('tasbih_counter'),
                    customBorder: const CircleBorder(),
                    onTap: _increment,
                    child: SizedBox(
                      width: 220,
                      height: 220,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(3),
                              child: CircularProgressIndicator(
                                value: _progress,
                                strokeWidth: 10,
                                strokeCap: StrokeCap.round,
                                backgroundColor: colorScheme.primary.withValues(
                                  alpha: 0.12,
                                ),
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                toArabicIndicDigits(_count),
                                key: const Key('tasbih_count'),
                                style: theme.textTheme.displayLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colorScheme.primary,
                                  height: 1,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'من ${toArabicIndicDigits(_target)}',
                                key: const Key('tasbih_target_label'),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 28,
              child: Center(
                child: _targetReached
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'تم بلوغ الهدف',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'الهدف',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              children: [
                for (final target in _tasbihTargets)
                  ChoiceChip(
                    key: Key('tasbih_target_$target'),
                    label: Text(toArabicIndicDigits(target)),
                    selected: target == _target,
                    showCheckmark: false,
                    onSelected: (_) => _selectTarget(target),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: OutlinedButton.icon(
                key: const Key('tasbih_reset'),
                onPressed: _count == 0 ? null : _reset,
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: const Text('تصفير العداد'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
