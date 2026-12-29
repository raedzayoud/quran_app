import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/tasbih/presentation/screens/tasbih_screen.dart';

String _text(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(Key(key))).data!;
}

Future<void> _tapCounter(WidgetTester tester, int times) async {
  for (var index = 0; index < times; index++) {
    await tester.tap(find.byKey(const Key('tasbih_counter')));
    await tester.pump();
  }
}

void main() {
  group('TasbihScreen', () {
    testWidgets(
      'counts, reaches target, changes target and phrase, and resets',
      (tester) async {
        tester.view.physicalSize = const Size(420, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const MaterialApp(home: TasbihScreen()));

        expect(_text(tester, 'tasbih_selected_phrase'), 'سبحان الله');
        expect(_text(tester, 'tasbih_count'), '٠');
        expect(_text(tester, 'tasbih_target_label'), 'من ٣٣');
        expect(find.text('تم بلوغ الهدف'), findsNothing);

        await _tapCounter(tester, 33);

        expect(_text(tester, 'tasbih_count'), '٣٣');
        expect(find.text('تم بلوغ الهدف'), findsOneWidget);

        await _tapCounter(tester, 1);

        expect(_text(tester, 'tasbih_count'), '٣٤');
        expect(find.text('تم بلوغ الهدف'), findsOneWidget);

        final target100 = find.byKey(const Key('tasbih_target_100'));
        await tester.ensureVisible(target100);
        await tester.pumpAndSettle();
        await tester.tap(target100);
        await tester.pump();

        expect(_text(tester, 'tasbih_target_label'), 'من ١٠٠');
        expect(_text(tester, 'tasbih_count'), '٣٤');
        expect(find.text('تم بلوغ الهدف'), findsNothing);

        final phrase = find.byKey(const ValueKey('tasbih_phrase_1'));
        await tester.ensureVisible(phrase);
        await tester.pumpAndSettle();
        await tester.tap(phrase);
        await tester.pumpAndSettle();

        expect(_text(tester, 'tasbih_selected_phrase'), 'الحمد لله');
        expect(_text(tester, 'tasbih_count'), '٠');
        expect(_text(tester, 'tasbih_target_label'), 'من ١٠٠');

        final target33 = find.byKey(const Key('tasbih_target_33'));
        await tester.ensureVisible(target33);
        await tester.pumpAndSettle();
        await tester.tap(target33);
        await tester.pump();
        expect(_text(tester, 'tasbih_target_label'), 'من ٣٣');

        await _tapCounter(tester, 2);
        expect(_text(tester, 'tasbih_count'), '٢');

        final reset = find.byKey(const Key('tasbih_reset'));
        await tester.ensureVisible(reset);
        await tester.pumpAndSettle();
        await tester.tap(reset);
        await tester.pump();

        expect(_text(tester, 'tasbih_count'), '٠');
        expect(find.text('تم بلوغ الهدف'), findsNothing);
      },
    );
  });
}
