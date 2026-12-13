
import 'dart:ui';
import 'package:flutter/material.dart';

const orange = Color(0xFFFF7900);
const background = Color(0xFF050910);
const surface = Color(0xFF171D28);

void main() {
  runApp(const PochtaApp());
}

class PochtaApp extends StatelessWidget {
  const PochtaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POCHTA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: orange,
          surface: surface,
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.1,
            colors: [
              Color(0xFF17283D),
              background,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Spacer(),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.6, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutBack,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: child,
                    );
                  },
                  child: const Icon(
                    Icons.mail_outline_rounded,
                    color: orange,
                    size: 125,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'POCHTA',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 5,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Мессенджер для важных людей',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white70,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: orange,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MainScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Начать',
                      style: TextStyle(fontSize: 19),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'POCHTA Messenger',
                  style: TextStyle(color: Colors.white38),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChatData {
  final String name;
  final String message;
  final String time;
  final int unread;
  final bool group;

  const ChatData(
    this.name,
    this.message,
    this.time,
    this.unread, {
    this.group = false,
  });
}

const chats = [
  ChatData('Братья', 'Будем в 19:00', '18:24', 3,
      group: true),
  ChatData('Руслан', 'Скинь, пожалуйста, файл', '17:51', 1),
  ChatData('Москва', 'Добрый вечер!', '16:40', 0,
      group: true),
  ChatData('Амина', 'Спасибо!', '15:27', 0),
  ChatData('Команда POCHTA',
      'Добро пожаловать!', '14:10', 0),
  ChatData('Динамо', 'Игра в субботу', '12:33', 0,
      group: true),
];

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  int filter = 0;
  bool searching = false;
  String query = '';

  final titles = [
    'Чаты',
    'Звонки',
    'Статусы',
    'Настройки',
  ];

  final icons = [
    Icons.chat_bubble_rounded,
    Icons.call_rounded,
    Icons.circle_outlined,
    Icons.settings_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final visibleChats = chats.where((chat) {
      final matchesFilter = filter == 0 ||
          (filter == 1 && !chat.group) ||
          (filter == 2 && chat.group);

      final matchesSearch = chat.name
          .toLowerCase()
          .contains(query.toLowerCase());

      return matchesFilter && matchesSearch;
    }).toList();

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        backgroundColor: background,
        title: const Row(
          children: [
            Icon(Icons.mail_outline_rounded,
                color: orange, size: 34),
            SizedBox(width: 10),
            Text(
              'POCHTA',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        actions: [
          if (tab == 0)
            IconButton(
              icon: Icon(searching
                  ? Icons.close
                  : Icons.search_rounded),
              onPressed: () => setState(() {
                searching = !searching;
                query = '';
              }),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titles[tab],
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (tab == 0) ...[
                if (searching)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      autofocus: true,
                      onChanged: (value) =>
                          setState(() => query = value),
                      decoration: const InputDecoration(
                        hintText: 'Поиск чатов',
                        prefixIcon: Icon(Icons.search),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(
                            Radius.circular(24),
                          ),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  children: List.generate(3, (index) {
                    return ChoiceChip(
                      label: Text(
                        ['Все', 'Личные', 'Группы'][index],
                      ),
                      selected: filter == index,
                      selectedColor: orange,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => filter = index),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: visibleChats.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: Colors.white10),
                    itemBuilder: (context, index) {
                      final chat = visibleChats[index];

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          radius: 27,
                          backgroundColor: surface,
                          child: Text(
                            chat.name[0],
                            style: const TextStyle(
                              color: orange,
                              fontSize: 23,
                            ),
                          ),
                        ),
                        title: Text(
                          chat.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          chat.message,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Text(
                              chat.time,
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                            if (chat.unread > 0)
                              Container(
                                margin:
                                    const EdgeInsets.only(top: 5),
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: orange,
                                  shape: BoxShape.circle,
                                ),
                                child: Text('${chat.unread}'),
                              ),
                          ],
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ChatScreen(chat: chat),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ] else
                Expanded(
                  child: Center(
                    child: Text(
                      '${titles[tab]} — в разработке',
                      style: const TextStyle(
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(34),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 24,
                sigmaY: 24,
              ),
              child: Container(
                height: 76,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(
                    color: Colors.white12,
                  ),
                ),
                child: Row(
                  children: List.generate(4, (index) {
                    final selected = tab == index;
                    return Expanded(
                      child: InkWell(
                        onTap: () =>
                            setState(() => tab = index),
                        child: AnimatedContainer(
                          duration:
                              const Duration(milliseconds: 250),
                          margin: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: selected
                                ? orange.withOpacity(0.13)
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(28),
                          ),
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Icon(
                                icons[index],
                                color: selected
                                    ? orange
                                    : Colors.white54,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                titles[index],
                                style: TextStyle(
                                  fontSize: 11,
                                  color: selected
                                      ? orange
                                      : Colors.white54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final ChatData chat;

  const ChatScreen({super.key, required this.chat});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  late final List<Map<String, dynamic>> messages;

  @override
  void initState() {
    super.initState();
    messages = [
      {'text': widget.chat.message, 'mine': false},
    ];
  }

  void send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({'text': text, 'mine': true});
    });

    controller.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: surface,
              child: Text(widget.chat.name[0]),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(widget.chat.name)),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              background,
              Color(0xFF101D30),
              background,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final mine = message['mine'] as bool;

                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth:
                              MediaQuery.of(context).size.width *
                                  0.75,
                        ),
                        margin:
                            const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: mine ? orange : surface,
                          borderRadius:
                              BorderRadius.circular(21),
                        ),
                        child: Text(
                          message['text'] as String,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        onSubmitted: (_) => send(),
                        decoration: InputDecoration(
                          hintText: 'Сообщение...',
                          filled: true,
                          fillColor: surface,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: orange,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: send,
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
