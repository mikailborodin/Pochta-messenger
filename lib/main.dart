
import 'dart:ui';
import 'package:flutter/material.dart';

const orange = Color(0xffff7900);
const dark = Color(0xff050910);
const glass = Color(0xff20242d);

void main() => runApp(const Pochta());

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
  int page = 0, tab = 0, filter = 0;
  String search = '';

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

  final messages = <int, List<String>>{};
  int active = 0;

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

  void go(int p) => setState(() => page = p);

  void notice(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s)),
      );

  Widget avatar(int i) => CircleAvatar(
    radius: 28,
    backgroundImage: AssetImage('assets/avatar$i.jpg'),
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

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: page == 0
          ? welcome()
          : page == 1 || page == 2
              ? auth()
              : page == 4
                  ? chat()
                  : mainPage(),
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

  // ДЕМОНСТРАЦИОННАЯ SMS-АВТОРИЗАЦИЯ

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
              onPressed: () =>
                  notice('Создание чатов требует сервера'),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Text(
          tabs[tab],
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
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
        Expanded(
          child: ListView(
            children: [
              for (int i = 0; i < names.length; i++)
                if (names[i]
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
                    onTap: () {
                      active = i;
                      go(4);
                    },
                  ),
            ],
          ),
        ),
      ] else
        Expanded(
          child: Center(
            child: tab == 3
                ? button(
                    'Выйти из демо',
                    () => go(0),
                    primary: false,
                  )
                : Text(
                    '${tabs[tab]} • сервер не подключён',
                  ),
          ),
        ),

      // НИЖНЯЯ НАВИГАЦИЯ LIQUID GLASS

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
                      onTap: () => setState(() => tab = i),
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
          onChanged: (v) => setState(() => search = v),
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

  // ОБЛАЧКО СООБЩЕНИЯ

  Widget bubble(String text, bool mine) => Align(
    alignment: mine
        ? Alignment.centerRight
        : Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      constraints: const BoxConstraints(maxWidth: 290),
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
            onPressed: () =>
                notice('Видеозвонки требуют LiveKit'),
            icon: const Icon(Icons.videocam_outlined),
          ),
          IconButton(
            onPressed: () =>
                notice('Звонки требуют LiveKit'),
            icon: const Icon(Icons.call_outlined),
          ),
        ],
      ),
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
                const Center(child: Text('Сегодня')),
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
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/stadium.jpg',
                        width: 240,
                      ),
                    ),
                  ),
                ],
                for (final m
                    in messages[active] ?? <String>[])
                  bubble(m, true),
              ],
            ),
          ],
        ),
      ),

      // ПОЛЕ ВВОДА

      Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            IconButton(
              onPressed: () =>
                  notice('Вложения требуют сервера'),
              icon: const Icon(Icons.add_circle_outline),
            ),
            Expanded(
              child: TextField(
                controller: msg,
                decoration: InputDecoration(
                  hintText: 'Сообщение...',
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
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

  // ЛОКАЛЬНАЯ ОТПРАВКА СООБЩЕНИЙ

  void send() {
    if (msg.text.trim().isEmpty) return;

    setState(() {
      (messages[active] ??= <String>[])
          .add(msg.text.trim());
      msg.clear();
    });
  }
}
