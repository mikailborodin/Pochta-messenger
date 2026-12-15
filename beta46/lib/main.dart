import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';
part 'rooms.dart';
part 'social.dart';
part 'design.dart';
part 'experience.dart';
part 'panels.dart';
part 'conversation.dart';

const orange = Color(0xffff8108), dark = Color(0xff030609);
const outgoing = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xffce5700), Color(0xffb03a00)],
);
const incoming = Color(0xff1a2534);
const warm = Color(0xffffca80);
final daylight = ValueNotifier(false);
bool get light => daylight.value;
Color get ink => light ? const Color(0xff17202d) : Colors.white;
Color get soft => light ? const Color(0xff586475) : const Color(0xffa3afbf);
Color get accent => light ? const Color(0xffad4600) : orange;

late SharedPreferences prefs;
late ui.Image sheet;
Future<void> setup() async {
  prefs = await SharedPreferences.getInstance();
  daylight.value = prefs.getBool("daylight") ?? false;
  final b = await rootBundle.load('assets/people.png');
  sheet = (await (await ui.instantiateImageCodec(
    b.buffer.asUint8List(b.offsetInBytes, b.lengthInBytes),
  )).getNextFrame()).image;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setup();
  runApp(const Pochta());
}

class Pochta extends StatelessWidget {
  const Pochta({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: daylight,
    builder: (_, bright, child) => MaterialApp(
      themeAnimationDuration: Duration.zero,
      debugShowCheckedModeBanner: false,
      theme:
          ThemeData(
            brightness: bright ? Brightness.light : Brightness.dark,
            platform: TargetPlatform.iOS,
            fontFamily: kIsWeb ? 'Roboto' : null,
            fontFamilyFallback: kIsWeb ? const ['PochtaEmoji'] : null,
          ).copyWith(
            platform: TargetPlatform.iOS,
            cupertinoOverrideTheme: CupertinoThemeData(
              primaryColor: accent,
              brightness: bright ? Brightness.light : Brightness.dark,
            ),
            textSelectionTheme: TextSelectionThemeData(
              cursorColor: accent,
              selectionColor: orange.withValues(alpha: .28),
              selectionHandleColor: accent,
            ),
            snackBarTheme: SnackBarThemeData(
              behavior: SnackBarBehavior.floating,
              backgroundColor: incoming,
              contentTextStyle: const TextStyle(color: Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            scaffoldBackgroundColor: bright ? const Color(0xfff4f5fa) : dark,
            dividerColor: light ? Colors.black12 : Colors.white10,
            colorScheme: bright
                ? ColorScheme.light(primary: accent, surface: Colors.white)
                : const ColorScheme.dark(
                    primary: orange,
                    surface: Color(0xff111924),
                  ),
            listTileTheme: ListTileThemeData(
              iconColor: ink,
              textColor: ink,
              contentPadding: EdgeInsets.symmetric(horizontal: 14),
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: InputBorder.none,
              isDense: true,
              hintStyle: TextStyle(color: soft),
            ),
          ),
      home: const Home(),
    ),
  );
}

class Slice extends CustomPainter {
  final Rect r;
  Slice(this.r);
  @override
  void paint(Canvas c, Size size) => c.drawImageRect(
    sheet,
    r,
    Offset.zero & size,
    Paint()..filterQuality = FilterQuality.high,
  );
  @override
  bool shouldRepaint(Slice old) => old.r != r;
}

Widget crop(
  double x,
  double y,
  double w,
  double h,
  double size, {
  double? height,
}) => CustomPaint(
  size: Size(size, height ?? size),
  painter: Slice(Rect.fromLTWH(x, y, w, h)),
);
Widget act(IconData i, VoidCallback f, {Color color = orange}) => IconButton(
  icon: Icon(i, color: color),
  onPressed: f,
);
Widget button(String title, VoidCallback f, {bool hot = true}) => Press(
  f,
  glass(
    SizedBox(
      height: 56,
      width: double.infinity,
      child: Center(
        child: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 19),
        ),
      ),
    ),
    hot: hot,
    radius: 30,
  ),
);
Widget title(String t, [double size = 30]) => Text(
  t,
  style: TextStyle(
    fontSize: size,
    color: ink,
    fontWeight: size < 21 ? FontWeight.w500 : FontWeight.w700,
    letterSpacing: size < 21 ? -.35 : -.9,
  ),
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
);
Widget block(List<Widget> children) => Container(
  margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
  clipBehavior: Clip.antiAlias,
  decoration: BoxDecoration(
    color: panel,
    borderRadius: BorderRadius.circular(22),
  ),
  child: Column(
    children: [
      for (final (j, w) in children.indexed) ...[
        if (j > 0)
          Divider(
            height: .5,
            thickness: .5,
            indent: 57,
            color: light ? Colors.black12 : Colors.white12,
          ),
        w,
      ],
    ],
  ),
);
Widget item(
  IconData icon,
  String label,
  VoidCallback f, {
  String? note,
  Color color = Colors.white,
}) => ListTile(
  minLeadingWidth: 26,
  minTileHeight: 52,
  horizontalTitleGap: 14,
  leading: Icon(
    icon,
    color: color == Colors.white
        ? ink
        : color == orange
        ? accent
        : color,
    size: 24,
    shadows: color == Colors.white
        ? null
        : [Shadow(color: color.withValues(alpha: .65), blurRadius: 11)],
  ),
  title: Text(label),
  subtitle: note == null
      ? null
      : Text(note, style: TextStyle(color: soft, fontSize: 13)),
  trailing: const Icon(CupertinoIcons.chevron_right, size: 16),
  onTap: f,
);
Widget screen(Widget content) => Scaffold(
  body: DecoratedBox(
    decoration: canvasStyle,
    child: SafeArea(child: content),
  ),
);
Widget gap([double n = 12]) => SizedBox(height: n, width: n);
Widget heading(String s, {Widget? end}) => Padding(
  padding: const EdgeInsets.fromLTRB(18, 8, 10, 10),
  child: Row(
    children: [
      Expanded(child: title(s)),
      ?end,
    ],
  ),
);
String now() => DateTime.now().toString().substring(11, 16);

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> {
  int contact(String name) {
    final idx = names.indexWhere((n) => n == name);
    if (idx >= 0 && kinds[idx] == 1) return idx;
    change(() {
      names.add(name);
      kinds.add(1);
      previews.add('Новый чат');
    });
    return names.length - 1;
  }

  int page = 0, tab = 0, filter = 0, active = 0;

  bool archive = false;

  String query = '';
  String profile = 'Ильяс';
  String bio = 'Важные люди рядом';

  final phone = TextEditingController();
  final code = TextEditingController();
  final message = TextEditingController();

  final names = <String>[
    'Братья',
    'Руслан',
    'Амина ❤️',
    'Команда POCHTA',
    'Проект',
  ];

  final kinds = <int>[2, 1, 1, 3, 2];

  final previews = <String>[
    'Магомед: Будем в 19:00',
    'Скинь, пожалуйста, файл',
    'Спасибо!',
    'Обновление 4.0 уже доступно',
    'Встреча завтра в 12:00',
  ];

  final chats = <String, List<String>>{};

  final recent = <int>[];
  void bump(int i) {
    recent.remove(i);
    recent.insert(0, i);
  }

  String draft(int i) => prefs.getString('draft-$i')?.trim() ?? '';
  String snippet(int i) {
    if (!(settings['Превью сообщений'] ?? true)) return 'Сообщение';
    if (draft(i).isNotEmpty) return 'Черновик · ${draft(i)}';
    final list = chats['$i'];
    if (list == null || list.isEmpty) return preview(i);
    final m = list.last;
    return m.startsWith('↪ ') && m.contains('\n')
        ? m.substring(m.indexOf('\n') + 1)
        : summary(m);
  }

  final pinned = <int>{};
  final archived = <int>{};
  final muted = <int>{};
  final read = <int>{};

  final statuses = <String>[];
  final calls = <String>[];

  final settings = <String, bool>{};

  final labels = ['Чаты', 'Звонки', 'Статусы', 'Контакты', 'Настройки'];

  static const tabs = [3, 1, 0, 4];
  final marked = <int>{};
  final removed = <int>{};
  bool unread(int i) => marked.contains(i) || (i < 2 && !read.contains(i));
  double fontSize = 17;
  String? avatarPhoto;
  bool get compact => settings['Компактный список'] ?? false;
  String preview(int i) =>
      settings['cleared$i'] == true ? 'Новый чат' : previews[i];
  // ЛОКАЛЬНОЕ ХРАНЕНИЕ

  @override
  void initState() {
    super.initState();

    page = prefs.getBool('betaLogin') == true ? 3 : 0;

    try {
      final d =
          jsonDecode(prefs.getString('betaData') ?? '{}')
              as Map<String, dynamic>;

      recent.addAll(List<int>.from(d['recent'] ?? []));
      names.addAll(List<String>.from(d['names'] ?? []));
      kinds.addAll(List<int>.from(d['kinds'] ?? []));

      while (previews.length < names.length) {
        previews.add('Новый чат');
      }

      for (final e in (d['chats'] as Map? ?? {}).entries) {
        chats[e.key.toString()] = List<String>.from(e.value);
      }

      for (final e in {
        'marked': marked,
        'removed': removed,
        'pinned': pinned,
        'archived': archived,
        'muted': muted,
        'read': read,
      }.entries) {
        e.value.addAll(List<int>.from(d[e.key] ?? []));
      }

      statuses.addAll(List<String>.from(d['statuses'] ?? []));

      calls.addAll(List<String>.from(d['calls'] ?? []));

      fontSize = (d['font'] as num? ?? 17).clamp(14, 22).toDouble();
      avatarPhoto = d['avatarPhoto'];
      profile = d['profile'] ?? profile;
      bio = d['bio'] ?? bio;

      handle = d['handle'] ?? handle;
      settings.addAll(Map<String, bool>.from(d['settings'] ?? {}));
      if (settings.containsKey('Световые линии'))
        settings.putIfAbsent('Обои чата', () => settings['Световые линии']!);
      for (final e in (d['folders'] as Map? ?? {}).entries) {
        folders[e.key as String] = Set<int>.from(e.value);
      }
    } catch (_) {}
  }

  void save() => prefs.setString(
    'betaData',
    jsonEncode({
      'names': names.skip(5).toList(),
      'kinds': kinds.skip(5).toList(),
      'chats': chats,
      'marked': marked.toList(),
      'removed': removed.toList(),
      'font': fontSize,
      'avatarPhoto': avatarPhoto,
      'recent': recent,
      'pinned': pinned.toList(),
      'archived': archived.toList(),
      'muted': muted.toList(),
      'read': read.toList(),
      'statuses': statuses,
      'calls': calls,
      'profile': profile,
      'bio': bio,
      'folders': folders.map((k, v) => MapEntry(k, v.toList())),
      'settings': settings,
      'handle': handle,
    }),
  );

  final changes = ValueNotifier<int>(0);
  String handle = '@ilyas';
  bool missed = false, reverseContacts = false;
  void change(VoidCallback fn) {
    if (!mounted) return;
    setState(fn);
    save();
    changes.value++;
  }

  Future<void> route(Widget Function() body) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => ValueListenableBuilder<int>(
          valueListenable: changes,
          builder: (_, v, child) => body(),
        ),
      ),
    );
  }

  void back() => Navigator.of(context).maybePop();
  Widget bar([String t = '']) => Row(
    children: [
      act(CupertinoIcons.chevron_left, back, color: ink),
      Expanded(child: title(t, 19)),
    ],
  );
  Future<String?> ask(String title, [String initial = '']) async {
    String v = initial;

    return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          initialValue: initial,
          autofocus: true,
          onChanged: (s) => v = s,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, v.trim()),
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  void notice(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  // СОЗДАНИЕ ЧАТОВ, ГРУПП И КАНАЛОВ

  Future<void> create(int kind) async {
    final n = await ask(
      ['', 'Новый контакт', 'Новая группа', 'Новый канал'][kind],
    );

    if (!mounted || n == null || n.isEmpty) return;

    change(() {
      names.add(n);
      kinds.add(kind);
      previews.add('Новый чат');
      bump(names.length - 1);
      folder = null;
      tab = 0;
      filter = 0;
      archive = false;
      query = '';
    });

    if (threadScroll.hasClients) threadScroll.jumpTo(0);
    open(names.length - 1);
  }

  void createMenu() => compose();
  @override
  void dispose() {
    threadScroll.dispose();
    changes.dispose();
    phone.dispose();
    message.dispose();
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => page == 3 ? mainPage() : welcome();
  Widget welcome() => Theme(
    data: ThemeData.dark(),
    child: Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: baseLight,
            child: CustomPaint(painter: Light(false)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(34, 0, 34, 18),
              child: Column(
                children: [
                  const Spacer(flex: 35),
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 780),
                    curve: Curves.easeOutBack,
                    tween: Tween(begin: .65, end: 1),
                    builder: (_, v, child) =>
                        Transform.scale(scale: v, child: child),
                    child: logo(120),
                  ),
                  const Text(
                    'POCHTA',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 55,
                      letterSpacing: -1.4,
                      height: 1.04,
                    ),
                  ),
                  gap(14),
                  const Text(
                    'Твои люди. Твои сообщения.\nТвой мир.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 19,
                      height: 1.36,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Spacer(flex: 49),
                  button('Начать', () => auth(false)),
                  gap(14),
                  button('Войти', () => auth(false), hot: false),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
  void auth(bool confirm) {
    final ctrl = confirm ? code : phone;
    ctrl.clear();
    route(
      () => screen(
        Column(
          children: [
            bar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  logo(46),
                  gap(),
                  Text(
                    confirm ? 'Код подтверждения' : 'Введите номер\nтелефона',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  gap(16),
                  Text(
                    confirm
                        ? 'Для бета-версии введите 123456'
                        : 'Тестовый вход без отправки SMS.\nМожно оставить этот номер.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: soft),
                  ),
                  gap(36),
                  glass(
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: ValueListenableBuilder(
                        valueListenable: ctrl,
                        builder: (_, v, child) => Text(
                          (confirm ? '' : '🇷🇺   +7  ') +
                              (v.text.isEmpty
                                  ? (confirm ? '— — — — — —' : '900 000 00 00')
                                  : v.text),
                          style: const TextStyle(fontSize: 21),
                        ),
                      ),
                    ),
                  ),
                  gap(46),
                  button('Продолжить', () {
                    if (!confirm) {
                      if (ctrl.text.isEmpty) ctrl.text = '9000000000';
                      if (ctrl.text.length != 10) {
                        notice('Нужно 10 цифр');
                        return;
                      }
                      auth(true);
                    } else if (ctrl.text == '123456') {
                      prefs.setBool('betaLogin', true);
                      Navigator.of(context).popUntil((r) => r.isFirst);
                      change(() {
                        page = 3;
                        tab = 0;
                      });
                      phone.clear();
                      code.clear();
                    } else {
                      code.clear();
                      notice('Тестовый код 123456');
                    }
                  }),
                  gap(14),
                  for (final keys in ['123', '456', '789', ' 0<'])
                    Row(
                      children: [
                        for (final k in keys.split(''))
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(3),
                              child: k == ' '
                                  ? gap()
                                  : GestureDetector(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        if (k == '<') {
                                          if (ctrl.text.isNotEmpty)
                                            ctrl.text = ctrl.text.substring(
                                              0,
                                              ctrl.text.length - 1,
                                            );
                                        } else if (ctrl.text.length <
                                            (confirm ? 6 : 10)) {
                                          ctrl.text += k;
                                        }
                                      },
                                      child: k == '<'
                                          ? dial(k)
                                          : glass(dial(k), radius: 9),
                                    ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void switchTab(int i) {
    if (i < 0 || i > 4) return;
    if (i == tab) {
      if (i == 0 && threadScroll.hasClients)
        threadScroll.animateTo(
          0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    setState(() {
      editing = false;
      selected.clear();
      previousTab = tab;
      tab = i;
      query = '';
    });
  }

  final threadScroll = ScrollController(keepScrollOffset: false);
  bool editing = false;
  final selected = <int>{};
  String? folder;
  final folders = <String, Set<int>>{};
  bool get storiesOn =>
      !compact && !archive && query.isEmpty && folder == null && !editing;
  int previousTab = 0;
  Widget mainPage() => screen(
    Stack(
      fit: StackFit.expand,
      children: [
        Column(
          children: [
            if (tab != 4) topLine(),
            Expanded(
              child: GestureDetector(
                onHorizontalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  final j = tabs.indexOf(tab) + (v < 0 ? 1 : -1);
                  if (v.abs() > 220 && j >= 0 && j < tabs.length)
                    switchTab(tabs[j]);
                },
                child: AnimatedSwitcher(
                  duration: (settings['Анимации интерфейса'] ?? true)
                      ? const Duration(milliseconds: 285)
                      : Duration.zero,
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, anim) {
                    final sign = tabs.indexOf(tab) >= tabs.indexOf(previousTab)
                        ? 1.0
                        : -1.0;
                    final arriving = child.key == ValueKey(tab);
                    return FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: Offset(sign * (arriving ? .17 : -.10), 0),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey(tab),
                    child: switch (tab) {
                      0 => chatList(),
                      1 => callList(),
                      2 => statusList(),
                      3 => contacts(),
                      _ => profilePage(),
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        if (MediaQuery.viewInsetsOf(context).bottom == 0)
          Align(
            alignment: Alignment.bottomCenter,
            child: editing && tab == 0 ? selectionBar() : dock(),
          ),
      ],
    ),
  );
  Widget avatar(int i, {double radius = 27}) => kinds[i] == 0
      ? CircleAvatar(
          radius: radius,
          backgroundColor: accent,
          child: const Icon(CupertinoIcons.bookmark_fill, color: Colors.white),
        )
      : names[i] == "Магомед"
      ? face(0, radius * 2)
      : i < 3
      ? face(i, radius * 2)
      : Container(
          width: radius * 2,
          height: radius * 2,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: i == 3
                ? outgoing
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: const [
                      [Color(0xff627c9a), Color(0xff293c52)],
                      [Color(0xffd69254), Color(0xff98422a)],
                      [Color(0xff528c8b), Color(0xff20434d)],
                    ][i % 3],
                  ),
          ),
          child: i == 3
              ? Icon(
                  CupertinoIcons.envelope,
                  size: radius * 1.14,
                  color: Colors.white,
                )
              : Text(
                  names[i].trim().isEmpty
                      ? '?'
                      : String.fromCharCode(
                          names[i].trim().runes.first,
                        ).toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: radius * .89,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        );
  Widget search() => searchBox((v) => setState(() => query = v));
  Widget folderBar() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(13, 5, 13, 9),
    child: Row(
      children: [
        for (final (j, t) in [
          'Все',
          'Личные',
          'Группы',
          'Каналы',
          ...folders.keys,
        ].indexed)
          Builder(
            builder: (_) {
              final active = j < 4
                  ? folder == null && filter == j
                  : folder == t;
              return Semantics(
                selected: active,
                button: true,
                child: GestureDetector(
                  onTap: () => setState(() {
                    filter = j < 4 ? j : 0;
                    folder = j >= 4 ? t : null;
                    selected.clear();
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 170),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 9,
                    ),
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: active ? null : panel,
                      gradient: active ? outgoing : null,
                      border: Border.all(
                        color: active
                            ? Colors.transparent
                            : ink.withValues(alpha: .07),
                      ),
                    ),
                    child: Text(
                      t,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : ink,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    ),
  );
  void toggle(Set<int> s, int i) => change(() {
    if (!s.add(i)) s.remove(i);
  });
  Widget chatList() {
    final order =
        <int>{...pinned, ...recent, ...List.generate(names.length, (i) => i)}
            .where(
              (i) =>
                  i >= 0 &&
                  i < names.length &&
                  !removed.contains(i) &&
                  (folder == null || folders[folder]?.contains(i) == true) &&
                  archive == archived.contains(i) &&
                  (filter == 0 || filter == kinds[i]) &&
                  (names[i].toLowerCase().contains(query.toLowerCase()) ||
                      snippet(i).toLowerCase().contains(query.toLowerCase()) ||
                      ((settings['Превью сообщений'] ?? true) &&
                          (chats['$i'] ?? <String>[]).any(
                            (m) => summary(
                              m,
                            ).toLowerCase().contains(query.toLowerCase()),
                          ))),
            )
            .toList();
    return ListView(
      controller: threadScroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.only(
        bottom: storiesOn
            ? (MediaQuery.sizeOf(context).height - 110.0 - 74 * order.length)
                  .clamp(94.0, 1200.0)
            : 94.0,
      ),
      children: [
        if (storiesOn) ColoredBox(color: panel, child: stories()),
        if (!editing)
          ColoredBox(
            key: const ValueKey('thread-search'),
            color: panel,
            child: search(),
          ),
        if (!editing &&
            (folders.isNotEmpty ||
                filter != 0 ||
                (settings['Фильтры'] ?? true)))
          folderBar(),
        if (archive || archived.isNotEmpty)
          TextButton(
            onPressed: () => setState(() => archive = !archive),
            child: Text(archive ? 'Все чаты' : 'Архив'),
          ),
        if (order.isEmpty)
          emptyState(
            query.isNotEmpty
                ? CupertinoIcons.search
                : archive
                ? CupertinoIcons.archivebox
                : CupertinoIcons.chat_bubble_2,
            query.isNotEmpty
                ? 'Ничего не найдено'
                : archive
                ? 'В архиве пока пусто'
                : 'Здесь пока нет чатов',
            query.isNotEmpty
                ? 'Попробуйте другое имя или слово из переписки.'
                : archive
                ? 'Смахните чат влево, чтобы перенести его в архив.'
                : 'Начните переписку или выберите другую папку.',
          ),
        for (final i in order)
          Dismissible(
            key: ValueKey('row$i'),
            direction: editing
                ? DismissDirection.none
                : DismissDirection.horizontal,
            background: slide(CupertinoIcons.pin, Alignment.centerLeft),
            secondaryBackground: slide(
              CupertinoIcons.archivebox,
              Alignment.centerRight,
            ),
            confirmDismiss: (d) async {
              HapticFeedback.mediumImpact();
              toggle(d == DismissDirection.startToEnd ? pinned : archived, i);
              return false;
            },
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: selected.contains(i)
                    ? orange.withValues(alpha: .11)
                    : pinned.contains(i)
                    ? panel
                    : null,
                border: Border(
                  bottom: BorderSide(
                    width: .5,
                    color: light ? Colors.black12 : Colors.white10,
                  ),
                ),
              ),
              child: ListTile(
                horizontalTitleGap: 14,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                leading: editing
                    ? Icon(
                        selected.contains(i)
                            ? CupertinoIcons.check_mark_circled_solid
                            : CupertinoIcons.circle,
                        color: accent,
                      )
                    : avatar(i, radius: compact ? 20 : 28),
                dense: compact,
                onTap: () => editing ? toggle(selected, i) : open(i),
                onLongPress: editing ? null : () => chatMenu(i),
                title: Row(
                  children: [
                    Flexible(child: title(names[i], 17)),
                    if (i == 3)
                      const Icon(Icons.verified, size: 17, color: orange),
                    if (pinned.contains(i))
                      const Icon(CupertinoIcons.pin_fill, size: 15),
                    if (muted.contains(i))
                      const Icon(CupertinoIcons.bell_slash, size: 16),
                  ],
                ),
                subtitle: Text(
                  snippet(i),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    color:
                        draft(i).isNotEmpty &&
                            (settings['Превью сообщений'] ?? true)
                        ? accent
                        : soft,
                  ),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      prefs.getString('time$i') ??
                          (i >= 5
                              ? ''
                              : [
                                  '18:24',
                                  '17:51',
                                  '16:40',
                                  '14:10',
                                  '12:33',
                                ][i % 5]),
                      style: TextStyle(color: soft, fontSize: 13),
                    ),
                    gap(3),
                    if ((settings['Значки непрочитанных'] ?? true) && unread(i))
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: muted.contains(i)
                            ? Colors.grey
                            : accent,
                        child: Text(
                          i == 0 && !read.contains(i) ? '3' : '1',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget slide(IconData i, Alignment a) => Container(
    alignment: a,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    color: i == CupertinoIcons.archivebox ? const Color(0xff344960) : orange,
    child: Icon(i, color: Colors.white),
  );
}
