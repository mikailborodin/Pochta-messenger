import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pochta/main.dart';

void main() {
  testWidgets('Edit profile, save a note and return to it after relaunch', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({'betaLogin': true});
    await t.runAsync(setup);
    await t.pumpWidget(const Pochta());
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      expect(f, findsOneWidget);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.text('Настройки'));
    await tap(find.text('Изм.'));
    await t.enterText(find.byType(TextFormField).first, 'Тест');
    await tap(find.byIcon(CupertinoIcons.check_mark));
    expect(find.text('Тест'), findsOneWidget);
    await tap(find.text('Избранное'));
    expect(find.byType(Room), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Важная заметка');
    await t.pumpAndSettle();
    await tap(find.byIcon(CupertinoIcons.arrow_up));
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(const Pochta());
    await t.pumpAndSettle();
    await tap(find.text('Настройки'));
    expect(find.text('Тест'), findsOneWidget);
    await tap(find.text('Избранное'));
    expect(find.text('Важная заметка'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
