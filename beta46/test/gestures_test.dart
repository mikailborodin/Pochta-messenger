import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pochta/main.dart';

void main() {
  testWidgets(
    'Safe area, pin, back gesture cancellation, sign-in persistence, settings dock',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(393, 852);
      t.view.padding = const FakeViewPadding(top: 59, bottom: 34);
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({'betaLogin': true});
      await t.runAsync(setup);
      await t.pumpWidget(const Pochta());
      await t.pumpAndSettle();
      Future<void> press(Finder f) async {
        await t.tap(f.first);
        await t.pumpAndSettle();
      }

      await t.drag(find.byKey(const ValueKey('row2')), const Offset(330, 0));
      await t.pumpAndSettle();
      expect(find.byIcon(CupertinoIcons.pin_fill), findsOneWidget);
      await press(find.byKey(const ValueKey('row2')));
      final finger = await t.startGesture(const Offset(3, 360));
      await finger.moveBy(const Offset(77, 0));
      await t.pump(const Duration(milliseconds: 200));
      await finger.moveBy(const Offset(-52, 0));
      await finger.up();
      await t.pumpAndSettle();
      expect(find.text('Сообщение...'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'Сохрани меня');
      await t.pumpAndSettle();
      await press(find.byIcon(CupertinoIcons.arrow_up));
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(const Pochta());
      await t.pumpAndSettle();
      expect(find.text('Сохрани меня'), findsOneWidget);
      await press(find.text('Настройки'));
      await t.ensureVisible(find.byIcon(CupertinoIcons.gear));
      await t.pumpAndSettle();
      await press(find.byIcon(CupertinoIcons.gear));
      await press(find.text('Контакты'));
      expect(find.text('Пригласить'), findsOneWidget);
      await press(find.text('Чаты').last);
      await press(find.byIcon(CupertinoIcons.square_pencil));
      expect(find.text('Создать группу'), findsOneWidget);
    },
  );
}
