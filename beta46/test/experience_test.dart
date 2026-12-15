import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pochta/main.dart';

void main() {
  testWidgets('Preview without read, manual unread, theme and relaunch', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(393, 852);
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({'betaLogin': true});
    await t.runAsync(setup);
    await t.pumpWidget(const Pochta());
    await t.pumpAndSettle();
    Future<void> press(String text) async {
      await t.tap(find.text(text).first);
      await t.pumpAndSettle();
    }

    Future<void> peek(int i) async {
      await t.longPress(find.byKey(ValueKey('row$i')));
      await t.pumpAndSettle();
    }

    await peek(0);
    expect(find.text('Пометить прочитанным'), findsOneWidget);
    await press('Закрепить');
    expect(jsonDecode(prefs.getString('betaData')!)['read'], isEmpty);
    await peek(2);
    expect(find.text('Обязательно ❤️'), findsOneWidget);
    await press('Пометить как новое');
    expect(jsonDecode(prefs.getString('betaData')!)['marked'], [2]);
    await peek(2);
    await press('Удалить чат');
    await press('Отмена');
    expect(find.byKey(const ValueKey('row2')), findsOneWidget);
    await press('Настройки');
    await t.ensureVisible(find.text('Оформление'));
    await t.pumpAndSettle();
    await press('Оформление');
    await press('Светлая тема');
    await press('Компактный список');
    await t.pumpWidget(const SizedBox.shrink());
    await t.runAsync(setup);
    await t.pumpWidget(const Pochta());
    await t.pumpAndSettle();
    expect(
      Theme.of(t.element(find.byType(Scaffold).first)).brightness,
      Brightness.light,
    );
    expect(find.text('Моя история'), findsNothing);
    await peek(2);
    expect(find.text('Пометить прочитанным'), findsOneWidget);
  });
}
