import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pochta/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final width in [375.0, 430.0]) {
    testWidgets('Welcome, login, messaging, views $width', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(width, width == 375 ? 667 : 932);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      await t.runAsync(setup);
      await t.pumpWidget(const Pochta());
      await t.pumpAndSettle();
      Future<void> tap(Finder f) async {
        expect(f, findsWidgets, reason: 'Missing tap target: $f');
        final target = f.first;
        await t.ensureVisible(target);
        // A scroll jump updates the offset before the viewport lays out its rows.
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      Future<void> text(String s) => tap(find.text(s));
      await text('Начать');
      await text('Продолжить');
      for (final k in '123456'.split('')) {
        await text(k);
      }
      await text('Продолжить');
      expect(find.text('Чаты'), findsWidgets);
      await tap(find.byKey(const ValueKey('row2')));
      await t.enterText(find.byType(TextField), 'Проверка');
      await t.pumpAndSettle();
      await tap(find.byIcon(CupertinoIcons.arrow_up));
      expect(find.text('Проверка'), findsOneWidget);
      await t.drag(find.text('Проверка'), const Offset(-320, 0));
      await t.pumpAndSettle();
      expect(find.text('Проверка'), findsNWidgets(2));
      await tap(find.byIcon(Icons.close));
      await text('Амина ❤️');
      expect(find.text('Локальный контакт'), findsOneWidget);
      await tap(find.byIcon(CupertinoIcons.phone));
      await tap(find.byIcon(Icons.call_end));
      await tap(find.byIcon(CupertinoIcons.video_camera));
      await tap(find.byIcon(Icons.call_end));
      await tap(find.byIcon(CupertinoIcons.chevron_left));
      await t.flingFrom(const Offset(2, 300), Offset(width * .85, 0), 1200);
      await t.pumpAndSettle();
      expect(find.text('Чаты'), findsWidgets);
      await tap(find.byKey(const ValueKey('row0')));
      expect(find.byType(Room), findsOneWidget);
      final groupTitle = find.descendant(
        of: find.byType(Room),
        matching: find.text('Братья'),
      );
      expect(groupTitle, findsOneWidget);
      await tap(groupTitle);
      expect(find.textContaining('Участники:'), findsOneWidget);
      await tap(find.byIcon(CupertinoIcons.chevron_left));
      await tap(find.byIcon(CupertinoIcons.chevron_left));
      await tap(find.byKey(const ValueKey('row3')));
      expect(find.text('Новости POCHTA'), findsOneWidget);
      await tap(find.byIcon(CupertinoIcons.chevron_left));
      for (final tab in ['Звонки', 'Контакты', 'Настройки']) {
        await text(tab);
      }
      await tap(find.byIcon(CupertinoIcons.gear));
      expect(find.text('Настройки'), findsWidgets);
      await tap(find.byIcon(CupertinoIcons.chevron_left));
      await text('Чаты');
      await t.drag(find.byKey(const ValueKey('row1')), const Offset(-365, 0));
      await t.pumpAndSettle();
      expect(find.text('Архив'), findsOneWidget);
      expect(prefs.getString('betaData'), contains('Проверка'));
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
