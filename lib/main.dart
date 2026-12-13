import 'dart:ui';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const orange = Color(0xffff7900);
const dark = Color(0xff05080d);

late SharedPreferences prefs;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  prefs = await SharedPreferences.getInstance();
  runApp(const Pochta());
}

class Pochta extends StatelessWidget {
  const Pochta({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: dark,
      colorScheme: const ColorScheme.dark(
        primary: orange,
        surface: Color(0xff151c26),
      ),
    ),
    home: const Home(),
  );
}

// ФИРМЕННЫЕ СВЕТЯЩИЕСЯ ЛИНИИ

class Lines extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    for (final k in [0, 1]) {
      final p = Path()
        ..moveTo(0, s.height * (k == 0 ? .23 : .83))
        ..cubicTo(
          s.width * .35,
          s.height * (k == 0 ? .05 : .62),
          s.width * .65,
          s.height * (k == 0 ? .30 : .95),
          s.width,
          s.height * (k == 0 ? .08 : .69),
        );

      final color =
          k == 0 ? const Color(0xff254467) : orange;

      c.drawPath(
        p,
        Paint()
          ..color = color.withOpacity(.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 15
          ..maskFilter =
              const MaskFilter.blur(BlurStyle.normal, 14),
      );

      c.drawPath(
        p,
        Paint()
          ..color = color.withOpacity(.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant Lines oldDelegate) => false;
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> {
  int page = 0, tab = 0, filter = 0, active = 0;

  bool archive = false;

  String query = '';
  String profile = 'Пользователь';
  String bio = 'Важные люди рядом';

  final phone = TextEditingController();
  final code = TextEditingController();
  final message = TextEditingController();

  final names = <String>[
    'Братья',
    'Руслан',
    'Амина',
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

  final pinned = <int>{};
  final archived = <int>{};
  final muted = <int>{};
  final read = <int>{};

  final statuses = <String>[];
  final calls = <String>[];

  final settings = <String, bool>{};

  final labels = [
    'Чаты',
    'Звонки',
    'Статусы',
    'Контакты',
    'Профиль',
  ];

  final icons = [
    Icons.chat_bubble_outline,
    Icons.call_outlined,
    Icons.circle_outlined,
    Icons.people_outline,
    Icons.person_outline,
  ];

  // ЛОКАЛЬНОЕ ХРАНЕНИЕ

  @override
  void initState() {
    super.initState();

    page = prefs.getBool('betaLogin') == true ? 3 : 0;

    try {
      final d = jsonDecode(
        prefs.getString('betaData') ?? '{}',
      ) as Map<String, dynamic>;

      names.addAll(List<String>.from(d['names'] ?? []));
      kinds.addAll(List<int>.from(d['kinds'] ?? []));

      while (previews.length < names.length) {
        previews.add('Новый чат');
      }

      for (final e in
          (d['chats'] as Map? ?? {}).entries) {
        chats[e.key.toString()] =
            List<String>.from(e.value);
      }

      for (final e in {
        'pinned': pinned,
        'archived': archived,
        'muted': muted,
        'read': read,
      }.entries) {
        e.value.addAll(
          List<int>.from(d[e.key] ?? []),
        );
      }

      statuses.addAll(
        List<String>.from(d['statuses'] ?? []),
      );

      calls.addAll(
        List<String>.from(d['calls'] ?? []),
      );

      profile = d['profile'] ?? profile;
      bio = d['bio'] ?? bio;

      settings.addAll(
        Map<String, bool>.from(d['settings'] ?? {}),
      );
    } catch (_) {}
  }

  void save() => prefs.setString(
    'betaData',
    jsonEncode({
      'names': names.skip(5).toList(),
      'kinds': kinds.skip(5).toList(),
      'chats': chats,
      'pinned': pinned.toList(),
      'archived': archived.toList(),
      'muted': muted.toList(),
      'read': read.toList(),
      'statuses': statuses,
      'calls': calls,
      'profile': profile,
      'bio': bio,
      'settings': settings,
    }),
  );

  void go(int p) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => page = p);
  }

  // LIQUID GLASS

  Widget glass(
    Widget child, {
    bool hot = false,
    double radius = 22,
  }) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: 12,
        sigmaY: 12,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: hot
                ? [
                    const Color(0xffffa52d),
                    orange,
                    const Color(0xffed5100),
                  ]
                : [
                    const Color(0xff303b49)
                        .withOpacity(.8),
                    const Color(0xff10151e)
                        .withOpacity(.88),
                  ],
          ),
          border: Border.all(
            color: hot ? orange : Colors.white12,
          ),
        ),
        child: child,
      ),
    ),
  );

  // ФИРМЕННЫЙ КОНВЕРТ

  Widget logo([double size = 90]) => Icon(
    Icons.mail_outline_rounded,
    size: size,
    color: orange,
    shadows: const [
      Shadow(
        color: orange,
        blurRadius: 24,
      ),
    ],
  );

  Widget action(
    IconData i,
    VoidCallback f, {
    Color color = orange,
  }) => IconButton(
    onPressed: f,
    icon: Icon(i, color: color),
  );

  Widget button(
    String text,
    VoidCallback f, {
    bool hot = true,
  }) => SizedBox(
    width: double.infinity,
    height: 48,
    child: glass(
      InkWell(
        onTap: f,
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ),
      hot: hot,
    ),
  );

  Widget avatar(int i, {double radius = 24}) =>
      CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xff263342),
        child: i == 3
            ? logo(radius)
            : kinds[i] == 2
                ? Icon(
                    Icons.group,
                    color: orange,
                    size: radius,
                  )
                : Text(
                    names[i].isEmpty
                        ? '?'
                        : names[i].substring(0, 1),
                    style: TextStyle(
                      color: orange,
                      fontSize: radius,
                    ),
                  ),
      );

  Future<String?> ask(
    String title, [
    String initial = '',
  ]) async {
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s)),
      );

  // СОЗДАНИЕ ЧАТОВ, ГРУПП И КАНАЛОВ

  Future<void> create(int kind) async {
    final n = await ask([
      '',
      'Новый контакт',
      'Новая группа',
      'Новый канал',
    ][kind]);

    if (!mounted || n == null || n.isEmpty) return;

    setState(() {
      names.add(n);
      kinds.add(kind);
      previews.add('Новый чат');
      tab = 0;
      filter = 0;
      archive = false;
      query = '';
    });

    save();
  }

  void createMenu() => showModalBottomSheet(
    context: context,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final k in [1, 2, 3])
            ListTile(
              title: Text([
                '',
                'Новый контакт',
                'Создать группу',
                'Создать канал',
              ][k]),
              onTap: () {
                Navigator.pop(c);
                create(k);
              },
            ),
        ],
      ),
    ),
  );

  void open(int i) {
    setState(() {
      active = i;
      read.add(i);
    });

    save();
    go(4);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: KeyedSubtree(
          key: ValueKey(page),
          child: page == 0
              ? welcome()
              : page < 3
                  ? auth()
                  : page == 4
                      ? conversation()
                      : page == 5
                          ? details()
                          : page == 6
                              ? settingsPage()
                              : mainPage(),
        ),
      ),
    ),
  );

  // ЭКРАН ПРИВЕТСТВИЯ

  Widget welcome() => Stack(
    fit: StackFit.expand,
    children: [
      CustomPaint(painter: Lines()),
      Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Spacer(),
            logo(110),
            const SizedBox(height: 18),
            const Text(
              'POCHTA',
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const Text(
              'Твои люди. Твои сообщения.\nТвой мир.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const Spacer(),
            button('Начать', () => go(1)),
            const SizedBox(height: 12),
            button(
              'Войти',
              () => go(1),
              hot: false,
            ),
            const SizedBox(height: 12),
            const Text(
              '4.0 • Локальная Beta',
              style: TextStyle(color: Colors.white54),
            ),
          ],
        ),
      ),
    ],
  );

  // АВТОРИЗАЦИЯ

  Widget auth() => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: action(
          Icons.arrow_back_ios,
          () => go(page - 1),
        ),
      ),
      const SizedBox(height: 48),
      logo(60),
      const SizedBox(height: 20),
      Text(
        page == 1
            ? 'Введите номер телефона'
            : 'Код подтверждения',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        'Тестовый вход • SMS не отправляется',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 24),
      glass(
        TextField(
          controller: page == 1 ? phone : code,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding: const EdgeInsets.all(16),
            hintText: page == 1
                ? '+7 900 000 00 00'
                : '123456',
          ),
        ),
      ),
      const SizedBox(height: 24),
      button('Продолжить', () {
        if (page == 1) {
          if (phone.text
                  .replaceAll(RegExp(r'\D'), '')
                  .length < 10) {
            notice('Введите вымышленный номер');
            return;
          }
          go(2);
        } else if (code.text == '123456') {
          prefs.setBool('betaLogin', true);
          go(3);
        } else {
          notice('Тестовый код: 123456');
        }
      }),
    ],
  );

  // ГЛАВНЫЙ ЭКРАН И НАВИГАЦИЯ

  Widget mainPage() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 12, 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                tab == 0 && archive
                    ? 'Архив'
                    : labels[tab],
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (tab == 0 || tab == 3)
              action(Icons.edit_square, createMenu),
            if (tab == 4)
              action(
                Icons.settings_outlined,
                () => go(6),
              ),
          ],
        ),
      ),
      Expanded(
        child: tab == 0
            ? chatList()
            : tab == 1
                ? callList()
                : tab == 2
                    ? statusList()
                    : tab == 3
                        ? contacts()
                        : profilePage(),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 5, 12, 8),
        child: glass(
          SizedBox(
            height: 65,
            child: Row(
              children: List.generate(
                5,
                (i) => Expanded(
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => tab = i);
                    },
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(
                          icons[i],
                          color: tab == i
                              ? orange
                              : Colors.white60,
                          size: 23,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 10,
                            color: tab == i
                                ? orange
                                : Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          radius: 30,
        ),
      ),
    ],
  );

  // СПИСОК ЧАТОВ

  Widget chatList() => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: glass(
          TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Поиск',
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: List.generate(
          4,
          (i) => Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 4,
              ),
              child: glass(
                InkWell(
                  onTap: () => setState(() => filter = i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                    ),
                    child: Center(
                      child: Text(
                        [
                          'Все',
                          'Личные',
                          'Группы',
                          'Каналы',
                        ][i],
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ),
                hot: filter == i,
              ),
            ),
          ),
        ),
      ),
      if (archived.isNotEmpty || archive)
        TextButton(
          onPressed: () => setState(
            () => archive = !archive,
          ),
          child: Text(archive ? 'Все чаты' : 'Архив'),
        ),
      Expanded(
        child: ListView(
          children: [
            for (final i in [
              ...pinned,
              ...List.generate(names.length, (i) => i)
                  .where((i) => !pinned.contains(i)),
            ])
              if (i < names.length &&
                  archived.contains(i) == archive &&
                  (filter == 0 || filter == kinds[i]) &&
                  names[i].toLowerCase().contains(
                    query.toLowerCase(),
                  ))
                ListTile(
                  onTap: () => open(i),
                  onLongPress: () => chatMenu(i),
                  leading: avatar(i),
                  title: Text(
                    names[i],
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    chats['$i']?.isNotEmpty == true
                        ? chats['$i']!.last
                        : previews[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Text(
                        [
                          '18:24',
                          '17:51',
                          '16:40',
                          '14:10',
                          '12:33',
                        ][i % 5],
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white54,
                        ),
                      ),
                      if (i < 2 && !read.contains(i))
                        CircleAvatar(
                          radius: 10,
                          backgroundColor: orange,
                          child: Text(
                            i == 0 ? '3' : '1',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    ],
  );

  void chatMenu(int i) => showModalBottomSheet(
    context: context,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in {
            'Закрепить / открепить': pinned,
            'Архив / вернуть': archived,
            'Без звука / со звуком': muted,
          }.entries)
            ListTile(
              title: Text(e.key),
              onTap: () {
                Navigator.pop(c);
                setState(() {
                  if (!e.value.add(i)) e.value.remove(i);
                });
                save();
              },
            ),
        ],
      ),
    ),
  );

  // СТЕКЛЯННЫЕ СООБЩЕНИЯ

  Widget bubble(String text, bool mine) => Align(
    alignment: mine
        ? Alignment.centerRight
        : Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: glass(
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(text),
              Text(
                mine ? 'Сейчас ✓✓' : '18:24',
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        hot: mine,
        radius: 17,
      ),
    ),
  );

  // ЭКРАН ПЕРЕПИСКИ

  Widget conversation() => Column(
    children: [
      Row(
        children: [
          action(
            Icons.arrow_back_ios,
            () => go(3),
            color: Colors.white,
          ),
          avatar(active, radius: 19),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              onTap: () => go(5),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    names[active],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Локальный чат',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
          ),
          action(
            Icons.call_outlined,
            () => call(active, false),
          ),
          action(
            Icons.videocam_outlined,
            () => call(active, true),
          ),
        ],
      ),
      Expanded(
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: Lines()),
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                const Center(child: Text('Сегодня')),
                bubble(previews[active], false),
                for (final m in
                    chats['$active'] ?? <String>[])
                  GestureDetector(
                    onLongPress: () => messageMenu(m),
                    child: bubble(m, true),
                  ),
              ],
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            action(Icons.attach_file, attachment),
            Expanded(
              child: glass(
                TextField(
                  controller: message,
                  onSubmitted: (_) => send(),
                  decoration: const InputDecoration(
                    hintText: 'Сообщение...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(12),
                  ),
                ),
              ),
            ),
            action(Icons.send, send),
          ],
        ),
      ),
    ],
  );

  void send() {
    final s = message.text.trim();

    if (s.isEmpty) return;

    setState(() {
      (chats['$active'] ??= []).add(s);
      message.clear();
    });

    save();
  }

  // ТЕСТОВЫЕ ВЛОЖЕНИЯ

  void attachment() => showModalBottomSheet(
    context: context,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final s in [
            'Фото',
            'Документ',
            'Голосовое сообщение',
          ])
            ListTile(
              title: Text('$s (демо)'),
              onTap: () {
                Navigator.pop(c);
                setState(
                  () => (chats['$active'] ??= [])
                      .add('[$s • тестовый образец]'),
                );
                save();
              },
            ),
        ],
      ),
    ),
  );

  void messageMenu(String m) => showModalBottomSheet(
    context: context,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Копировать'),
            onTap: () {
              Clipboard.setData(ClipboardData(text: m));
              Navigator.pop(c);
            },
          ),
          ListTile(
            title: const Text('Ответить'),
            onTap: () {
              Navigator.pop(c);
              message.text = '↪ $m\n';
            },
          ),
          ListTile(
            title: const Text('Удалить'),
            onTap: () {
              Navigator.pop(c);
              setState(
                () => chats['$active']?.remove(m),
              );
              save();
            },
          ),
        ],
      ),
    ),
  );

  // АУДИО И ВИДЕОЗВОНКИ

  void call(int i, bool video) {
    setState(
      () => calls.insert(
        0,
        '${names[i]} • ${video ? 'Видео' : 'Аудио'} • демо',
      ),
    );

    save();

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CallScreen(
          name: names[i],
          video: video,
        ),
      ),
    );
  }

  Widget callList() => ListView(
    children: [
      for (final s in calls)
        ListTile(
          leading: const Icon(
            Icons.call,
            color: orange,
          ),
          title: Text(s),
        ),
      for (final i in List.generate(names.length, (i) => i))
        ListTile(
          leading: avatar(i),
          title: Text(names[i]),
          subtitle: const Text('Тестовый вызов'),
          trailing: action(
            Icons.call,
            () => call(i, false),
          ),
          onTap: () => call(i, true),
        ),
    ],
  );

  // СТАТУСЫ И ИСТОРИИ

  Widget statusList() => ListView(
    padding: const EdgeInsets.all(12),
    children: [
      ListTile(
        leading: const Icon(
          Icons.add_circle_outline,
          color: orange,
          size: 38,
        ),
        title: const Text('Мой статус'),
        subtitle: const Text('Добавить'),
        onTap: () async {
          final s = await ask('Новый статус');

          if (!mounted || s == null || s.isEmpty) return;

          setState(() => statuses.insert(0, s));
          save();
        },
      ),
      for (final s in statuses)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: glass(
            SizedBox(
              height: 130,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: Lines()),
                  Center(child: Text(s)),
                  Align(
                    alignment: Alignment.topRight,
                    child: action(
                      Icons.delete_outline,
                      () {
                        setState(() => statuses.remove(s));
                        save();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  // КОНТАКТЫ

  Widget contacts() => ListView(
    children: [
      for (final k in [1, 2, 3])
        ListTile(
          leading: const Icon(
            Icons.add_circle_outline,
            color: orange,
          ),
          title: Text([
            '',
            'Новый контакт',
            'Создать группу',
            'Создать канал',
          ][k]),
          onTap: () => create(k),
        ),
      const Divider(),
      for (final i in List.generate(names.length, (i) => i))
        ListTile(
          leading: avatar(i),
          title: Text(names[i]),
          onTap: () => open(i),
        ),
    ],
  );

  // ИНФОРМАЦИЯ О ЧАТЕ, ГРУППЕ И КАНАЛЕ

  Widget details() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: action(
          Icons.arrow_back_ios,
          () => go(4),
        ),
      ),
      Center(child: avatar(active, radius: 48)),
      const SizedBox(height: 12),
      Center(
        child: Text(
          names[active],
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          action(
            Icons.call,
            () => call(active, false),
          ),
          action(
            Icons.videocam,
            () => call(active, true),
          ),
        ],
      ),
      glass(
        Column(
          children: [
            ListTile(
              title: const Text('Медиа и файлы'),
              onTap: () => notice(
                'Локальные тестовые вложения',
              ),
            ),
            SwitchListTile(
              title: const Text('Уведомления (локально)'),
              value: !muted.contains(active),
              onChanged: (v) {
                setState(
                  () => v
                      ? muted.remove(active)
                      : muted.add(active),
                );
                save();
              },
            ),
            ListTile(
              title: const Text('Тип чата'),
              subtitle: Text([
                '',
                'Личный',
                'Группа',
                'Канал',
              ][kinds[active]]),
            ),
          ],
        ),
      ),
    ],
  );

  // ПРОФИЛЬ

  Widget profilePage() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Center(
        child: CircleAvatar(
          radius: 48,
          backgroundColor: const Color(0xff263342),
          child: logo(48),
        ),
      ),
      const SizedBox(height: 12),
      Center(
        child: Text(
          profile,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      Center(child: Text(bio)),
      const SizedBox(height: 24),
      glass(
        Column(
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Изменить профиль'),
              onTap: () async {
                final s = await ask('Имя', profile);

                if (!mounted || s == null || s.isEmpty) {
                  return;
                }

                setState(() => profile = s);
                save();
              },
            ),
            ListTile(
              title: const Text('О себе'),
              onTap: () async {
                final s = await ask('О себе', bio);

                if (!mounted || s == null) return;

                setState(() => bio = s);
                save();
              },
            ),
            ListTile(
              title: const Text('Настройки'),
              onTap: () => go(6),
            ),
          ],
        ),
      ),
    ],
  );

  // НАСТРОЙКИ

  Widget settingsPage() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: action(
          Icons.arrow_back_ios,
          () => go(3),
        ),
      ),
      const Text(
        'Настройки',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 16),
      glass(
        Column(
          children: [
            for (final s in [
              'Уведомления',
              'Звук',
              'Тактильный отклик',
            ])
              SwitchListTile(
                title: Text(s),
                subtitle: const Text(
                  'Локальная настройка Beta',
                ),
                value: settings[s] ?? true,
                onChanged: (v) {
                  setState(() => settings[s] = v);
                  save();
                },
              ),
            const ListTile(
              title: Text('Оформление'),
              subtitle: Text('Liquid Glass Premium'),
            ),
            const ListTile(
              title: Text('Приватность'),
              subtitle: Text(
                'Данные хранятся локально; сервер отключён',
              ),
            ),
            const ListTile(
              title: Text('Язык'),
              subtitle: Text('Русский'),
            ),
            const ListTile(
              title: Text('О приложении'),
              subtitle: Text('POCHTA 4.0 Beta'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      button(
        'Выйти',
        () {
          prefs.setBool('betaLogin', false);
          go(0);
        },
        hot: false,
      ),
    ],
  );

  @override
  void dispose() {
    phone.dispose();
    code.dispose();
    message.dispose();
    super.dispose();
  }
}

// ПОЛНОЭКРАННЫЙ ИНТЕРФЕЙС ЗВОНКА

class CallScreen extends StatefulWidget {
  final String name;
  final bool video;

  const CallScreen({
    super.key,
    required this.name,
    required this.video,
  });

  @override
  State<CallScreen> createState() => _CallScreen();
}

class _CallScreen extends State<CallScreen> {
  bool mute = false;
  bool speaker = false;
  bool camera = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: Lines()),
          Column(
            children: [
              const Spacer(),
              Icon(
                widget.video
                    ? Icons.videocam_outlined
                    : Icons.mail_outline,
                size: 100,
                color: orange,
              ),
              const SizedBox(height: 20),
              Text(
                widget.name,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                widget.video
                    ? 'Демонстрация видеозвонка'
                    : 'Демонстрация аудиозвонка',
              ),
              const Text(
                'Нет сетевого соединения и доступа к камере',
              ),
              const Spacer(),
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    onPressed: () => setState(
                      () => mute = !mute,
                    ),
                    icon: Icon(
                      mute ? Icons.mic_off : Icons.mic,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(
                      () => speaker = !speaker,
                    ),
                    icon: Icon(
                      Icons.volume_up,
                      color: speaker
                          ? orange
                          : Colors.white,
                    ),
                  ),
                  if (widget.video)
                    IconButton(
                      onPressed: () => setState(
                        () => camera = !camera,
                      ),
                      icon: Icon(
                        camera
                            ? Icons.videocam
                            : Icons.videocam_off,
                      ),
                    ),
                  FloatingActionButton(
                    backgroundColor: Colors.red,
                    onPressed: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.call_end,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ],
      ),
    ),
  );
}
