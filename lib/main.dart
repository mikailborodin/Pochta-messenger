
import 'dart:ui';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

const orange = Color(0xffff7900);
const dark = Color(0xff050910);
const glass = Color(0xff20242d);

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
    title: 'POCHTA',
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: dark,
      colorScheme: const ColorScheme.dark(
        primary: orange,
        surface: glass,
      ),
    ),
    home: const Home(),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> {
  int page = 0;
  int tab = 0;
  int filter = 0;
  int active = 0;

  String search = '';
  String profile = 'Пользователь';
  String reply = '';

  bool showArchive = false;

  final phone = TextEditingController();
  final code = TextEditingController();
  final msg = TextEditingController();

  final names = [
    'Братья',
    'Руслан',
    'Москва',
    'Амина',
    'Команда POCHTA',
    'Динамо',
  ];

  final previews = [
    'Магомед: Будем в 19:00',
    'Скинь, пожалуйста, файл',
    'Фото',
    'Спасибо! ❤️',
    'Добро пожаловать в POCHTA!',
    'Игра в субботу, идём?',
  ];

  final times = [
    '18:24',
    '17:51',
    '16:40',
    '15:27',
    '14:10',
    '12:33',
  ];

  final tabs = [
    'Чаты',
    'Звонки',
    'Статусы',
    'Настройки',
  ];

  final icons = [
    Icons.chat_bubble,
    Icons.call,
    Icons.circle_outlined,
    Icons.settings,
  ];

  final messages = <int, List<String>>{};
  final pinned = <int>{};
  final archived = <int>{};
  final muted = <int>{};
  final statuses = <String>[];
  final calls = <String>[];

  // ВОССТАНОВЛЕНИЕ ДАННЫХ

  @override
  void initState() {
    super.initState();

    try {
      final d = jsonDecode(
        prefs.getString('data') ?? '{}',
      ) as Map<String, dynamic>;

      for (final e in
          (d['messages'] as Map<String, dynamic>? ?? {})
              .entries) {
        messages[int.parse(e.key)] =
            List<String>.from(e.value as List);
      }

      names.addAll(
        List<String>.from(d['names'] as List? ?? []),
      );

      while (previews.length < names.length) {
        previews.add('Новый чат');
        times.add('');
      }

      pinned.addAll(
        List<int>.from(d['pinned'] as List? ?? []),
      );

      archived.addAll(
        List<int>.from(d['archived'] as List? ?? []),
      );

      muted.addAll(
        List<int>.from(d['muted'] as List? ?? []),
      );

      statuses.addAll(
        List<String>.from(d['statuses'] as List? ?? []),
      );

      calls.addAll(
        List<String>.from(d['calls'] as List? ?? []),
      );

      profile =
          d['profile'] as String? ?? 'Пользователь';

      page = prefs.getBool('login') == true ? 3 : 0;
    } catch (_) {}
  }

  // СОХРАНЕНИЕ ДАННЫХ

  void save() {
    prefs.setString(
      'data',
      jsonEncode({
        'messages': messages.map(
          (k, v) => MapEntry(k.toString(), v),
        ),
        'names': names.skip(6).toList(),
        'pinned': pinned.toList(),
        'archived': archived.toList(),
        'muted': muted.toList(),
        'statuses': statuses,
        'calls': calls,
        'profile': profile,
      }),
    );
  }

  // ДИАЛОГ ВВОДА

  Future<String?> ask(String title) async {
    String value = '';

    return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextField(
          autofocus: true,
          onChanged: (v) => value = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(c, value.trim()),
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  // СОЗДАНИЕ ЧАТА

  Future<void> addChat() async {
    final n = await ask('Название нового чата');

    if (!mounted || n == null || n.isEmpty) return;

    setState(() {
      names.add(n);
      previews.add('Новый чат');
      times.add('');
      filter = 0;
      search = '';
      showArchive = false;
      tab = 0;
    });

    save();
  }

  void toggle(Set<int> set, int i) {
    setState(() {
      if (!set.add(i)) set.remove(i);
    });

    save();
  }

  // КОНТЕКСТНОЕ МЕНЮ ЧАТА

  void chatMenu(int i) {
    showModalBottomSheet(
      context: context,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in <(String, Set<int>)>[
              ('Закрепить / открепить', pinned),
              ('Архивировать / вернуть', archived),
              ('Без звука / со звуком', muted),
            ])
              ListTile(
                title: Text(entry.$1),
                onTap: () {
                  Navigator.pop(c);
                  toggle(entry.$2, i);
                },
              ),
          ],
        ),
      ),
    );
  }

  // ТЕСТОВЫЕ ЗВОНКИ

  Future<void> demoCall(bool video) async {
    setState(
      () => calls.insert(
        0,
        '${names[active]} • ${video ? 'Видео' : 'Аудио'} • демо',
      ),
    );

    save();

    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(names[active]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            avatar(active),
            const SizedBox(height: 16),
            const Text(
              'Имитация звонка. Соединения нет.',
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Завершить'),
          ),
        ],
      ),
    );
  }

  // ЗВОНКИ, СТАТУСЫ И НАСТРОЙКИ

  Widget otherTab() => ListView(
    children: tab == 1
        ? [
            const ListTile(
              title: Text('История тестовых звонков'),
            ),
            for (final c in calls)
              ListTile(
                leading: const Icon(Icons.call),
                title: Text(c),
              ),
          ]
        : tab == 2
            ? [
                ListTile(
                  leading: const Icon(
                    Icons.add_circle,
                    color: orange,
                  ),
                  title: const Text(
                    'Добавить текстовый статус',
                  ),
                  onTap: () async {
                    final v = await ask('Новый статус');

                    if (!mounted ||
                        v == null ||
                        v.isEmpty) {
                      return;
                    }

                    setState(
                      () => statuses.insert(0, v),
                    );

                    save();
                  },
                ),
                for (final s in statuses)
                  ListTile(
                    title: Text(s),
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (c) => AlertDialog(
                        content: Text(s),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(c),
                            child: const Text('Закрыть'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ]
            : [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(profile),
                  subtitle: const Text('Изменить имя'),
                  onTap: () async {
                    final v = await ask('Имя');

                    if (!mounted ||
                        v == null ||
                        v.isEmpty) {
                      return;
                    }

                    setState(() => profile = v);
                    save();
                  },
                ),
                const ListTile(
                  title: Text('POCHTA 3.0'),
                  subtitle: Text(
                    'Локальная тестовая версия • без сервера',
                  ),
                ),
                ListTile(
                  title: const Text('Выйти'),
                  onTap: () {
                    prefs.setBool('login', false);
                    go(0);
                  },
                ),
              ],
  );

  // НАВИГАЦИЯ

  void go(int p) {
    FocusManager.instance.primaryFocus?.unfocus();

    setState(() => page = p);

    if (p == 3) {
      prefs.setBool('login', true);
    }
  }

  void notice(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s)),
      );

  Widget avatar(int i) => CircleAvatar(
    radius: 28,
    backgroundImage: AssetImage(
      'assets/avatar${i % 6}.jpg',
    ),
  );

  Widget button(
    String text,
    VoidCallback action, {
    bool primary = true,
  }) => SizedBox(
    width: double.infinity,
    height: 52,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: primary ? orange : glass,
        foregroundColor: Colors.white,
      ),
      onPressed: action,
      child: Text(
        text,
        style: const TextStyle(fontSize: 17),
      ),
    ),
  );

  @override
  void dispose() {
    phone.dispose();
    code.dispose();
    msg.dispose();
    super.dispose();
  }

  // АНИМИРОВАННЫЕ ПЕРЕХОДЫ

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: KeyedSubtree(
          key: ValueKey(page),
          child: page == 0
              ? welcome()
              : page == 1 || page == 2
                  ? auth()
                  : page == 4
                      ? chat()
                      : mainPage(),
        ),
      ),
    ),
  );

  // ЭКРАН ПРИВЕТСТВИЯ

  Widget welcome() => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        'assets/city.jpg',
        fit: BoxFit.cover,
        opacity: const AlwaysStoppedAnimation(.35),
      ),
      Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              dark,
              Colors.transparent,
              dark,
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Spacer(),
            const Icon(
              Icons.mail_outline_rounded,
              color: orange,
              size: 126,
            ),
            const Text(
              'POCHTA',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Мессенджер\nдля важных людей',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 23),
            ),
            const Spacer(),
            button('Начать', () => go(1)),
            const SizedBox(height: 12),
            button(
              'Войти по номеру',
              () => go(1),
              primary: false,
            ),
            const SizedBox(height: 24),
            const Text(
              'Тестовая версия • без реальных SMS',
              style: TextStyle(color: Colors.white54),
            ),
          ],
        ),
      ),
    ],
  );

  // АВТОРИЗАЦИЯ

  Widget auth() => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: () => go(page - 1),
            icon: const Icon(Icons.arrow_back_ios),
          ),
        ),
        const Spacer(),
        const Icon(
          Icons.mail_outline,
          color: orange,
          size: 76,
        ),
        Text(
          page == 1
              ? 'Номер телефона'
              : 'Код подтверждения',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: page == 1 ? phone : code,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            filled: true,
            hintText: page == 1
                ? '+7 900 000 00 00'
                : '123456',
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Демо: используйте вымышленный номер и код 123456',
        ),
        const SizedBox(height: 24),
        button('Продолжить', () {
          if (page == 1) {
            if (phone.text
                    .replaceAll(RegExp(r'\D'), '')
                    .length < 10) {
              notice('Введите тестовый номер');
              return;
            }

            go(2);
          } else if (code.text == '123456') {
            go(3);
          } else {
            notice('Неверный тестовый код');
          }
        }),
        const Spacer(),
      ],
    ),
  );

  // ГЛАВНЫЙ ЭКРАН

  Widget mainPage() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(
              Icons.mail_outline,
              color: orange,
              size: 40,
            ),
            const SizedBox(width: 8),
            const Text(
              'POCHTA',
              style: TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => showSearch(),
              icon: const Icon(Icons.search),
            ),
            IconButton(
              onPressed: addChat,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
        ),
        child: Text(
          tabs[tab],
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // ФИЛЬТРЫ ЧАТОВ

      if (tab == 0) ...[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: List.generate(
              4,
              (i) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 3,
                ),
                child: ChoiceChip(
                  label: Text(
                    ['Все', 'Личные', 'Группы', 'Каналы'][i],
                  ),
                  selected: filter == i,
                  selectedColor: orange,
                  showCheckmark: false,
                  onSelected: (_) =>
                      setState(() => filter = i),
                ),
              ),
            ),
          ),
        ),

        // АРХИВ

        TextButton(
          onPressed: () =>
              setState(() => showArchive = !showArchive),
          child: Text(
            showArchive ? 'Все чаты' : 'Архив',
          ),
        ),

        // СПИСОК ЧАТОВ

        Expanded(
          child: ListView(
            children: [
              for (final i in [
                ...pinned,
                ...List.generate(
                  names.length,
                  (i) => i,
                ).where((i) => !pinned.contains(i)),
              ])
                if (archived.contains(i) == showArchive &&
                    names[i]
                        .toLowerCase()
                        .contains(search.toLowerCase()) &&
                    (filter == 0 ||
                        filter == 1 && [1, 3].contains(i) ||
                        filter == 2 && [0, 2, 5].contains(i) ||
                        filter == 3 && i == 4))
                  ListTile(
                    leading: avatar(i),
                    title: Text(
                      names[i],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      messages[i]?.isNotEmpty == true
                          ? messages[i]!.last
                          : previews[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(
                      times[i],
                      style: const TextStyle(
                        color: Colors.white54,
                      ),
                    ),
                    onLongPress: () => chatMenu(i),
                    onTap: () {
                      active = i;
                      reply = '';
                      go(4);
                    },
                  ),
            ],
          ),
        ),
      ] else
        Expanded(child: otherTab()),

      // LIQUID GLASS NAVIGATION

      Padding(
        padding: const EdgeInsets.all(12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 20,
              sigmaY: 20,
            ),
            child: Container(
              color: glass,
              height: 76,
              child: Row(
                children: List.generate(
                  4,
                  (i) => Expanded(
                    child: InkWell(
                      onTap: () =>
                          setState(() => tab = i),
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            icons[i],
                            color: tab == i
                                ? orange
                                : Colors.white54,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            tabs[i],
                            style: TextStyle(
                              fontSize: 11,
                              color: tab == i
                                  ? orange
                                  : Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  // ПОИСК

  void showSearch() {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Поиск'),
        content: TextField(
          autofocus: true,
          onChanged: (v) =>
              setState(() => search = v),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => search = '');
              Navigator.pop(c);
            },
            child: const Text('Сбросить'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  // ОБЛАЧКА СООБЩЕНИЙ

  Widget bubble(String text, bool mine) => Align(
    alignment: mine
        ? Alignment.centerRight
        : Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      constraints: const BoxConstraints(
        maxWidth: 290,
      ),
      decoration: BoxDecoration(
        color: mine ? orange : glass,
        borderRadius: BorderRadius.circular(21),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16),
      ),
    ),
  );

  // ЭКРАН ПЕРЕПИСКИ

  Widget chat() => Column(
    children: [
      Row(
        children: [
          IconButton(
            onPressed: () => go(3),
            icon: const Icon(Icons.arrow_back_ios),
          ),
          avatar(active),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              names[active],
              style: const TextStyle(fontSize: 20),
            ),
          ),
          IconButton(
            onPressed: () => demoCall(true),
            icon: const Icon(Icons.videocam_outlined),
          ),
          IconButton(
            onPressed: () => demoCall(false),
            icon: const Icon(Icons.call_outlined),
          ),
        ],
      ),

      // ФОН И ИСТОРИЯ СООБЩЕНИЙ

      Expanded(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/city.jpg',
              fit: BoxFit.cover,
              opacity: const AlwaysStoppedAnimation(.3),
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Center(
                  child: Text('Сегодня'),
                ),
                bubble(
                  active == 2
                      ? 'Салам, как дела?'
                      : previews[active],
                  false,
                ),
                if (active == 2) ...[
                  bubble(
                    'Всё нормально, ты как?',
                    true,
                  ),
                  bubble(
                    'Тоже отлично. Встречаемся сегодня?',
                    false,
                  ),
                  bubble(
                    'Да, давай в 19:00 у метро, как обычно.',
                    true,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/stadium.jpg',
                        width: 240,
                      ),
                    ),
                  ),
                ],

                for (final m
                    in messages[active] ?? <String>[])
                  m == '[Фото]'
                      ? Align(
                          alignment: Alignment.centerRight,
                          child: Image.asset(
                            'assets/stadium.jpg',
                            width: 220,
                          ),
                        )
                      : GestureDetector(
                          onLongPress: () =>
                              messageMenu(m),
                          child: bubble(m, true),
                        ),
              ],
            ),
          ],
        ),
      ),

      // ВВОД И ВЛОЖЕНИЯ

      Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            IconButton(
              onPressed: () => showModalBottomSheet(
                context: context,
                builder: (c) => SafeArea(
                  child: ListTile(
                    leading: const Icon(Icons.image),
                    title: const Text(
                      'Тестовое фото стадиона',
                    ),
                    onTap: () {
                      Navigator.pop(c);

                      setState(
                        () => (messages[active] ??=
                                <String>[])
                            .add('[Фото]'),
                      );

                      save();
                    },
                  ),
                ),
              ),
              icon: const Icon(
                Icons.add_circle_outline,
              ),
            ),
            Expanded(
              child: TextField(
                controller: msg,
                decoration: InputDecoration(
                  hintText: reply.isEmpty
                      ? 'Сообщение...'
                      : 'Ответ на сообщение',
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => send(),
              ),
            ),
            IconButton(
              onPressed: send,
              icon: const Icon(
                Icons.send,
                color: orange,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  // МЕНЮ СООБЩЕНИЙ

  void messageMenu(String m) {
    showModalBottomSheet(
      context: context,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Копировать'),
              onTap: () {
                Clipboard.setData(
                  ClipboardData(text: m),
                );
                Navigator.pop(c);
              },
            ),
            ListTile(
              title: const Text('Ответить'),
              onTap: () {
                Navigator.pop(c);
                setState(() => reply = m);
              },
            ),
            ListTile(
              title: const Text('Удалить локально'),
              onTap: () {
                Navigator.pop(c);
                setState(
                  () => messages[active]?.remove(m),
                );
                save();
              },
            ),
          ],
        ),
      ),
    );
  }

  // ОТПРАВКА СООБЩЕНИЙ

  void send() {
    if (msg.text.trim().isEmpty) return;

    setState(() {
      (messages[active] ??= <String>[]).add(
        reply.isEmpty
            ? msg.text.trim()
            : '↪ $reply\n${msg.text.trim()}',
      );

      reply = '';
      msg.clear();
    });

    save();
  }
}
