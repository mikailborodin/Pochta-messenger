import 'package:flutter/material.dart';

void main() => runApp(const PochtaApp());

const Color pochtaBg = Color(0xFF080B14);
const Color pochtaPanel = Color(0xFF141A28);
const Color pochtaPanel2 = Color(0xFF1D2535);
const Color pochtaOrange = Color(0xFFFF9418);
const Color pochtaMuted = Color(0xFF9AA4B8);

class PochtaApp extends StatelessWidget {
  const PochtaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pochta',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: pochtaBg,
        colorScheme: const ColorScheme.dark(
          primary: pochtaOrange,
          secondary: pochtaOrange,
          surface: pochtaPanel,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: pochtaBg,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class ChatData {
  ChatData(this.name, this.message, this.time, this.avatar,
      {this.unread = 0, this.online = false, this.pinned = false});
  final String name;
  String message;
  String time;
  final String avatar;
  int unread;
  final bool online;
  final bool pinned;
}

final List<ChatData> demoChats = [
  ChatData('Алина ❤️', 'Я скучаю по тебе...', '21:45', 'А',
      unread: 2, online: true, pinned: true),
  ChatData('Руслан', 'Отлично, брат!', '20:32', 'Р', unread: 1),
  ChatData('Мадина', 'Хорошо, спасибо!', '19:18', 'М'),
  ChatData('Артур', 'Давай встретимся?', '17:50', 'А'),
  ChatData('Семья', 'Фото', '15:27', 'С'),
  ChatData('Работа', 'Документы отправил', 'Вчера', 'Р'),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  String search = '';

  final titles = const [
    'Чаты',
    'Обновления',
    'Сообщества',
    'Звонки',
    'Профиль'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: pochtaOrange,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(Icons.mail_rounded, color: Colors.white),
            ),
            const SizedBox(width: 11),
            Text(titles[tab],
                style: const TextStyle(
                    fontSize: 25, fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Поиск',
            onPressed: () => showSearch(
              context: context,
              delegate: PochtaSearchDelegate(),
            ),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Новое действие',
            onPressed: () => _showNewAction(context),
            icon: const Icon(Icons.edit_square, color: pochtaOrange),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: IndexedStack(
        index: tab,
        children: const [
          ChatsTab(),
          UpdatesTab(),
          CommunitiesTab(),
          CallsTab(),
          ProfileTab(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(14, 5, 14, 10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF171D2B),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.white.withOpacity(.07)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.3),
                blurRadius: 20,
                offset: const Offset(0, 7),
              )
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.chat_bubble_rounded, 'Чаты', 0),
              _navItem(Icons.circle_outlined, 'Обновления', 1),
              _navItem(Icons.groups_rounded, 'Сообщества', 2),
              _navItem(Icons.call_rounded, 'Звонки', 3),
              _navItem(Icons.person_outline_rounded, 'Профиль', 4),
            ],
          ),
        ),
      ),
      floatingActionButton: tab == 0
          ? FloatingActionButton(
              backgroundColor: pochtaOrange,
              foregroundColor: Colors.black,
              onPressed: () => _showNewAction(context),
              child: const Icon(Icons.edit_rounded),
            )
          : null,
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final selected = tab == index;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => setState(() => tab = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 22,
                color: selected ? pochtaOrange : pochtaMuted),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                  fontSize: 10,
                  color: selected ? pochtaOrange : pochtaMuted,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w400,
                )),
          ],
        ),
      ),
    );
  }

  void _showNewAction(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: pochtaPanel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Новое действие',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _actionTile(Icons.person_add_alt_1, 'Новый контакт',
                  'Добавить человека в контакты'),
              _actionTile(Icons.group_add, 'Новая группа',
                  'Создать групповой чат'),
              _actionTile(Icons.campaign_outlined, 'Новое сообщество',
                  'Объединить людей по интересам'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionTile(
      IconData icon, String title, String subtitle) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: pochtaOrange.withOpacity(.15),
        child: Icon(icon, color: pochtaOrange),
      ),
      title: Text(title),
      subtitle: Text(subtitle,
          style: const TextStyle(color: pochtaMuted)),
      onTap: () => Navigator.pop(context),
    );
  }
}

class ChatsTab extends StatelessWidget {
  const ChatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
      children: [
        TextField(
          decoration: InputDecoration(
            hintText: 'Поиск',
            prefixIcon: const Icon(Icons.search, color: pochtaMuted),
            filled: true,
            fillColor: pochtaPanel2,
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 105,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              StoryAvatar(name: 'Моя история', letter: '+', add: true),
              StoryAvatar(name: 'Алина', letter: 'А', viewed: false),
              StoryAvatar(name: 'Руслан', letter: 'Р', viewed: false),
              StoryAvatar(name: 'Мадина', letter: 'М'),
              StoryAvatar(name: 'Артур', letter: 'А'),
              StoryAvatar(name: 'Семья', letter: 'С'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ...demoChats.map((chat) => ChatTile(chat: chat)),
      ],
    );
  }
}class StoryAvatar extends StatelessWidget {
  const StoryAvatar({
    super.key,
    required this.name,
    required this.letter,
    this.add = false,
    this.viewed = true,
  });

  final String name;
  final String letter;
  final bool add;
  final bool viewed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: add
                    ? pochtaOrange
                    : viewed
                        ? const Color(0xFF65718B)
                        : pochtaOrange,
                width: 2,
              ),
            ),
            child: CircleAvatar(
              radius: 27,
              backgroundColor:
                  add ? pochtaPanel2 : avatarColor(letter),
              child: add
                  ? const Icon(Icons.add,
                      color: pochtaOrange, size: 28)
                  : Text(
                      letter,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class ChatTile extends StatelessWidget {
  const ChatTile({super.key, required this.chat});

  final ChatData chat;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConversationScreen(chat: chat),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: avatarColor(chat.avatar),
                  child: Text(
                    chat.avatar,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (chat.online)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: const Color(0xFF39C879),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: pochtaBg,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    chat.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: pochtaMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chat.time,
                  style: const TextStyle(
                    color: pochtaMuted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 7),
                if (chat.unread > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFF2865E8),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${chat.unread}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 17),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, required this.chat});

  final ChatData chat;

  @override
  State<ConversationScreen> createState() =>
      _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final controller = TextEditingController();

  final messages = <Map<String, dynamic>>[];

  @override
  void initState() {
    super.initState();

    messages.addAll([
      {
        'text': 'Я скучаю по тебе...',
        'mine': false,
        'time': '21:40'
      },
      {
        'text': 'Я тоже ❤️',
        'mine': true,
        'time': '21:42'
      },
      {
        'text': 'Скоро увидимся?',
        'mine': false,
        'time': '21:43'
      },
      {
        'text': 'Обязательно ❤️',
        'mine': true,
        'time': '21:45'
      },
    ]);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void send() {
    final value = controller.text.trim();

    if (value.isEmpty) return;

    setState(() {
      messages.add({
        'text': value,
        'mine': true,
        'time': TimeOfDay.now().format(context),
      });

      widget.chat.message = value;
      widget.chat.time = 'Сейчас';
    });

    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 35,
        titleSpacing: 4,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: avatarColor(widget.chat.avatar),
              child: Text(widget.chat.avatar),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.chat.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.chat.online
                        ? 'В сети'
                        : 'был(а) недавно',
                    style: const TextStyle(
                      fontSize: 11,
                      color: pochtaMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _callInfo('Аудиозвонок'),
            icon: const Icon(
              Icons.call,
              color: pochtaOrange,
            ),
          ),
          IconButton(
            onPressed: () => _callInfo('Видеозвонок'),
            icon: const Icon(
              Icons.videocam,
              color: pochtaOrange,
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => _callInfo(v),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'Информация о контакте',
                child: Text('Профиль'),
              ),
              PopupMenuItem(
                value: 'Поиск в чате',
                child: Text('Поиск'),
              ),
              PopupMenuItem(
                value: 'Очистить чат',
                child: Text('Очистить чат'),
              ),
            ],
          ),
        ],
      ),      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final m = messages[i];
                final mine = m['mine'] as bool;

                return Align(
                  alignment: mine
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints:
                        const BoxConstraints(maxWidth: 290),
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.fromLTRB(
                        14, 10, 12, 7),
                    decoration: BoxDecoration(
                      color:
                          mine ? pochtaOrange : pochtaPanel2,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(17),
                        topRight: const Radius.circular(17),
                        bottomLeft:
                            Radius.circular(mine ? 17 : 4),
                        bottomRight:
                            Radius.circular(mine ? 4 : 17),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.end,
                      children: [
                        Text(
                          m['text'],
                          style: TextStyle(
                            color: mine
                                ? Colors.black
                                : Colors.white,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${m['time']}${mine ? '  ✓✓' : ''}',
                          style: TextStyle(
                            color: mine
                                ? Colors.black.withOpacity(.55)
                                : pochtaMuted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding:
                  const EdgeInsets.fromLTRB(10, 5, 10, 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () =>
                        _callInfo('Прикрепление файла'),
                    icon: const Icon(
                      Icons.attach_file,
                      color: pochtaMuted,
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => send(),
                      decoration: InputDecoration(
                        hintText: 'Сообщение...',
                        filled: true,
                        fillColor: pochtaPanel2,
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  CircleAvatar(
                    backgroundColor: pochtaOrange,
                    child: IconButton(
                      onPressed: send,
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.black,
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

  void _callInfo(String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$action — демонстрационный режим интерфейса',
        ),
        backgroundColor: pochtaPanel2,
      ),
    );
  }
}

class UpdatesTab extends StatelessWidget {
  const UpdatesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Статус',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        const ListTile(
          leading: CircleAvatar(
            backgroundColor: pochtaPanel2,
            child: Icon(
              Icons.add,
              color: pochtaOrange,
            ),
          ),
          title: Text('Добавить статус'),
          subtitle: Text(
            'Поделитесь фото, видео или текстом',
            style: TextStyle(color: pochtaMuted),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Недавние обновления',
          style: TextStyle(
            color: pochtaMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        const StoryRow(
          name: 'Алина',
          letter: 'А',
          time: 'Сегодня, 21:10',
        ),
        const StoryRow(
          name: 'Руслан',
          letter: 'Р',
          time: 'Сегодня, 19:42',
        ),
        const StoryRow(
          name: 'Мадина',
          letter: 'М',
          time: 'Сегодня, 17:05',
        ),
      ],
    );
  }
}

class StoryRow extends StatelessWidget {
  const StoryRow({
    super.key,
    required this.name,
    required this.letter,
    required this.time,
  });

  final String name;
  final String letter;
  final String time;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: pochtaOrange,
              width: 2,
            ),
          ),
          child: CircleAvatar(
            backgroundColor: avatarColor(letter),
            child: Text(letter),
          ),
        ),
        title: Text(name),
        subtitle: Text(
          time,
          style: const TextStyle(color: pochtaMuted),
        ),
        onTap: () =>
            ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Просмотр статуса — демо-режим',
            ),
          ),
        ),
      );
}

class CommunitiesTab extends StatelessWidget {
  const CommunitiesTab({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF26334D),
                  Color(0xFF151C2B),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.groups_rounded,
                  color: pochtaOrange,
                  size: 34,
                ),
                SizedBox(height: 12),
                Text(
                  'Объединяйте людей',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Создавайте сообщества, группы и тематические пространства.',
                  style: TextStyle(color: pochtaMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: pochtaPanel2,
              child: Icon(
                Icons.add,
                color: pochtaOrange,
              ),
            ),
            title: const Text('Создать сообщество'),
            onTap: () => _demoMessage(context),
          ),
          const ListTile(
            leading: CircleAvatar(
              child: Icon(Icons.family_restroom),
            ),
            title: Text('Семья'),
            subtitle: Text(
              'Общая группа',
              style: TextStyle(color: pochtaMuted),
            ),
          ),
        ],
      );
}class CallsTab extends StatelessWidget {
  const CallsTab({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Недавние',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _callRow(
            context,
            'Алина ❤️',
            'Сегодня, 21:20',
            Icons.call_made,
          ),
          _callRow(
            context,
            'Руслан',
            'Вчера, 18:45',
            Icons.call_received,
          ),
          _callRow(
            context,
            'Мадина',
            'Понедельник, 12:10',
            Icons.videocam,
          ),
        ],
      );

  Widget _callRow(
    BuildContext context,
    String name,
    String time,
    IconData type,
  ) =>
      ListTile(
        leading: const CircleAvatar(
          backgroundColor: pochtaPanel2,
          child: Icon(
            Icons.person,
            color: Colors.white,
          ),
        ),
        title: Text(name),
        subtitle: Text(
          time,
          style: const TextStyle(color: pochtaMuted),
        ),
        trailing: IconButton(
          icon: const Icon(
            Icons.call,
            color: pochtaOrange,
          ),
          onPressed: () => _demoMessage(context),
        ),
      );
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 15),
          const Center(
            child: CircleAvatar(
              radius: 43,
              backgroundColor: pochtaPanel2,
              child: Icon(
                Icons.person,
                size: 46,
                color: pochtaOrange,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Мой профиль',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Center(
            child: Text(
              'Твои люди. Твои сообщения. Твой мир.',
              style: TextStyle(
                color: pochtaMuted,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 25),
          _setting(
            Icons.person_outline,
            'Имя и фотография',
          ),
          _setting(
            Icons.lock_outline,
            'Конфиденциальность',
          ),
          _setting(
            Icons.security,
            'Безопасность',
          ),
          _setting(
            Icons.notifications_none,
            'Уведомления',
          ),
          _setting(
            Icons.chat_bubble_outline,
            'Настройки чатов',
          ),
          _setting(
            Icons.storage_outlined,
            'Данные и хранилище',
          ),
          _setting(
            Icons.help_outline,
            'Помощь',
          ),
          _setting(
            Icons.info_outline,
            'О приложении Pochta',
          ),
        ],
      );

  Widget _setting(IconData icon, String title) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          icon,
          color: pochtaOrange,
        ),
        title: Text(title),
        trailing: const Icon(
          Icons.chevron_right,
          color: pochtaMuted,
        ),
        onTap: () {},
      );
}

class PochtaSearchDelegate extends SearchDelegate<String> {
  @override
  String get searchFieldLabel => 'Поиск в Pochta';

  @override
  List<Widget>? buildActions(BuildContext context) => [
        IconButton(
          onPressed: () => query = '',
          icon: const Icon(Icons.clear),
        )
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        onPressed: () => close(context, ''),
        icon: const Icon(Icons.arrow_back),
      );

  @override
  Widget buildResults(BuildContext context) => _results();

  @override
  Widget buildSuggestions(BuildContext context) => _results();

  Widget _results() {
    final found = demoChats
        .where((c) =>
            c.name.toLowerCase().contains(query.toLowerCase()) ||
            c.message.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView(
      children: found
          .map(
            (c) => ListTile(
              leading: CircleAvatar(
                backgroundColor: avatarColor(c.avatar),
                child: Text(c.avatar),
              ),
              title: Text(c.name),
              subtitle: Text(c.message),
            ),
          )
          .toList(),
    );
  }
}

Color avatarColor(String value) {
  const colors = [
    Color(0xFF344A70),
    Color(0xFF665078),
    Color(0xFF80543D),
    Color(0xFF315D59),
    Color(0xFF665E39),
  ];

  return colors[value.codeUnitAt(0) % colors.length];
}

void _demoMessage(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Эта функция пока представлена демонстрационным экраном.',
      ),
      backgroundColor: pochtaPanel2,
    ),
  );
}
