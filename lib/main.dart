
import 'package:flutter/material.dart';

void main() {
  runApp(const PochtaApp());
}

const Color navy = Color(0xFF101827);
const Color panel = Color(0xFF1B2638);
const Color orange = Color(0xFFFF8A35);
const Color white = Color(0xFFF5F7FA);
const Color muted = Color(0xFF8995A8);

class PochtaApp extends StatelessWidget {
  const PochtaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POCHTA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        fontFamily: 'Arial',
        colorScheme: const ColorScheme.dark(
          primary: orange,
          surface: panel,
        ),
      ),
      home: const PochtaHome(),
    );
  }
}

class PochtaHome extends StatefulWidget {
  const PochtaHome({super.key});

  @override
  State<PochtaHome> createState() => _PochtaHomeState();
}

class _PochtaHomeState extends State<PochtaHome> {
  int selectedTab = 0;

  final List<Map<String, dynamic>> chats = [
    {
      'name': 'Александр',
      'message': 'Увидимся сегодня?',
      'time': '04:02',
      'initial': 'А',
      'unread': 2,
      'online': true,
    },
    {
      'name': 'Мария',
      'message': 'Отправила тебе фотографии',
      'time': '03:45',
      'initial': 'М',
      'unread': 0,
      'online': true,
    },
    {
      'name': 'Рабочая группа',
      'message': 'Илья: Отлично, договорились',
      'time': 'Вчера',
      'initial': 'Р',
      'unread': 5,
      'online': false,
    },
    {
      'name': 'Дмитрий',
      'message': 'Спасибо!',
      'time': 'Вчера',
      'initial': 'Д',
      'unread': 0,
      'online': false,
    },
    {
      'name': 'Анна',
      'message': 'Хорошего вечера ❤️',
      'time': 'Пн',
      'initial': 'А',
      'unread': 0,
      'online': false,
    },
  ];

  final List<String> titles = [
    'Сообщения',
    'Контакты',
    'Звонки',
    'Профиль',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        elevation: 0,
        titleSpacing: 22,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: orange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.mark_email_unread_rounded,
                color: navy,
                size: 23,
              ),
            ),
            const SizedBox(width: 11),
            const Text(
              'POCHTA',
              style: TextStyle(
                color: white,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                fontSize: 21,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.camera_alt_outlined, color: white),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.edit_square, color: orange),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: selectedTab,
        children: [
          buildMessages(),
          buildPlaceholder(Icons.people_outline, 'Контакты'),
          buildPlaceholder(Icons.call_outlined, 'Звонки'),
          buildPlaceholder(Icons.person_outline, 'Профиль'),
        ],
      ),
      floatingActionButton: selectedTab == 0
          ? FloatingActionButton(
              backgroundColor: orange,
              foregroundColor: navy,
              onPressed: () {},
              child: const Icon(Icons.edit, size: 25),
            )
          : null,
      bottomNavigationBar: buildBottomBar(),
    );
  }

  Widget buildMessages() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Поиск сообщений',
              hintStyle: const TextStyle(color: muted),
              prefixIcon: const Icon(Icons.search, color: muted),
              filled: true,
              fillColor: panel,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Последние чаты',
                style: TextStyle(
                  color: white,
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
              Text(
                '${chats.length} чатов',
                style: const TextStyle(color: muted, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            itemCount: chats.length,
            separatorBuilder: (_, __) => const Divider(
              color: Color(0xFF273246),
              height: 1,
              indent: 78,
            ),
            itemBuilder: (context, index) {
              final chat = chats[index];
              final unread = chat['unread'] as int;

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 8,
                ),
                leading: Stack(
                  children: [
                    CircleAvatar(
                      radius: 27,
                      backgroundColor: const Color(0xFF30415A),
                      child: Text(
                        chat['initial'] as String,
                        style: const TextStyle(
                          color: orange,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (chat['online'] == true)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: const Color(0xFF39C98A),
                            shape: BoxShape.circle,
                            border: Border.all(color: navy, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                title: Text(
                  chat['name'] as String,
                  style: const TextStyle(
                    color: white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    chat['message'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: muted, fontSize: 13),
                  ),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      chat['time'] as String,
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                    const SizedBox(height: 7),
                    if (unread > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: orange,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                            color: navy,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        name: chat['name'] as String,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildPlaceholder(IconData icon, String title) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: orange, size: 55),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              color: white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Раздел POCHTA',
            style: TextStyle(color: muted),
          ),
        ],
      ),
    );
  }

  Widget buildBottomBar() {
    final icons = [
      Icons.chat_bubble_outline,
      Icons.people_outline,
      Icons.call_outlined,
      Icons.person_outline,
    ];

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(15, 5, 15, 10),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: const Color(0xFF303C50)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(icons.length, (index) {
            final active = selectedTab == index;

            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() => selectedTab = index),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 5,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icons[index],
                      color: active ? orange : muted,
                      size: 23,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      titles[index],
                      style: TextStyle(
                        color: active ? orange : muted,
                        fontSize: 10,
                        fontWeight:
                            active ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class ChatScreen extends StatelessWidget {
  final String name;

  const ChatScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: Text(
          name,
          style: const TextStyle(color: white, fontSize: 17),
        ),
        iconTheme: const IconThemeData(color: white),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.call_outlined),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Column(
        children: [
          const Expanded(
            child: Center(
              child: Text(
                'Начните общение в POCHTA',
                style: TextStyle(color: muted),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.attach_file, color: orange),
                  ),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Сообщение...',
                        hintStyle: const TextStyle(color: muted),
                        filled: true,
                        fillColor: panel,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: orange,
                    child: IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.send_rounded,
                        color: navy,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
