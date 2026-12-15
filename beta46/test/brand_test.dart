import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pochta/main.dart';

void main() {
  testWidgets('Brand, draft restore and pinned order after sending', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({
      'betaLogin': true,
      'betaData': jsonEncode({
        'pinned': [0],
      }),
    });
    await t.runAsync(setup);
    await t.pumpWidget(const Pochta());
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      expect(f, findsOneWidget);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Finder row(int i) => find.byKey(ValueKey('row$i'));
    expect(
      Theme.of(t.element(find.byType(Scaffold).first)).colorScheme.primary,
      const Color(0xffff8108),
    );
    await tap(row(2));
    await t.enterText(find.byType(TextField), 'Увидимся завтра');
    await t.pumpAndSettle();
    await tap(find.byIcon(CupertinoIcons.chevron_left));
    expect(find.text('Черновик · Увидимся завтра'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(const Pochta());
    await t.pumpAndSettle();
    await tap(row(2));
    expect(
      t.widget<TextField>(find.byType(TextField)).controller!.text,
      'Увидимся завтра',
    );
    await tap(find.byIcon(CupertinoIcons.arrow_up));
    await tap(find.byIcon(CupertinoIcons.chevron_left));
    expect(prefs.getString('draft-2'), null);
    expect(t.getTopLeft(row(0)).dy < t.getTopLeft(row(2)).dy, true);
    expect(t.getTopLeft(row(2)).dy < t.getTopLeft(row(1)).dy, true);
    await t.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('Hidden previews do not show drafts', (t) async {
    SharedPreferences.setMockInitialValues({
      'betaLogin': true,
      'draft-0': 'Приватный текст',
      'betaData': jsonEncode({
        'settings': {'Превью сообщений': false},
      }),
    });
    await t.runAsync(setup);
    await t.pumpWidget(const Pochta());
    await t.pumpAndSettle();
    expect(find.textContaining('Приватный текст'), findsNothing);
    expect(find.text('Сообщение'), findsWidgets);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
