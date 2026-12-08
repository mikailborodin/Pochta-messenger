import 'dart:async';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarBrightness: Brightness.dark),
  );
  runApp(const PochtaApp());
}

class PochtaApp extends StatefulWidget {
  const PochtaApp({super.key});

  @override
  State<PochtaApp> createState() => _PochtaAppState();
}

class _PochtaAppState extends State<PochtaApp> {
  bool _isDarkTheme = true;
  bool _isAuthorized = true;
  String _userName = 'Ильяс';
  String _userPhone = '+7 (999) 842-19-03';
  String _userUsername = '@ilyas_pochta';
  String _userBio = 'Твои люди. Твои сообщения. Твой мир.';
  int _avatarColorIndex = 0;

  void _toggleTheme(bool value) {
    setState(() {
      _isDarkTheme = value;
    });
  }

  void _updateProfile({
    String? name,
    String? username,
    String? bio,
    int? avatarIndex,
  }) {
    setState(() {
      if (name != null) _userName = name;
      if (username != null) _userUsername = username;
      if (bio != null) _userBio = bio;
      if (avatarIndex != null) _avatarColorIndex = avatarIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pochta',
      debugShowCheckedModeBanner: false,
      theme: _isDarkTheme ? _buildDarkTheme() : _buildLightTheme(),
      home: _isAuthorized
          ? MainNavigationShell(
              isDarkTheme: _isDarkTheme,
              onThemeChanged: _toggleTheme,
              userName: _userName,
              userPhone: _userPhone,
              userUsername: _userUsername,
              userBio: _userBio,
              avatarColorIndex: _avatarColorIndex,
              onUpdateProfile: _updateProfile,
              onLogout: () => setState(() => _isAuthorized = false),
            )
          : WelcomeScreen(
              onLoginSuccess: () => setState(() => _isAuthorized = true),
            ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF060B19),
      primaryColor: const Color(0xFFFF8A00),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFFF8A00),
        secondary: Color(0xFF1D6CE0),
        surface: Color(0xFF0F172A),
        onSurface: Colors.white,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white, fontFamily: '.SF Pro Display'),
        bodyMedium: TextStyle(color: Color(0xFFCBD5E1), fontFamily: '.SF Pro Text'),
      ),
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      primaryColor: const Color(0xFFFF7A00),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFFF7A00),
        secondary: Color(0xFF1D6CE0),
        surface: Colors.white,
        onSurface: Color(0xFF0F172A),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Color(0xFF0F172A), fontFamily: '.SF Pro Display'),
        bodyMedium: TextStyle(color: Color(0xFF334155), fontFamily: '.SF Pro Text'),
      ),
    );
  }
}

// ============================================================================
// ЭКРАН ПРИВЕТСТВИЯ (КАК НА ПЕРВОМ IPHONE РЕФЕРЕНСА)
// ============================================================================
class WelcomeScreen extends StatelessWidget {
  final VoidCallback onLoginSuccess;

  const WelcomeScreen({super.key, required this.onLoginSuccess});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.0, -0.35),
            radius: 1.1,
            colors: [
              Color(0xFF14388C),
              Color(0xFF081229),
              Color(0xFF040711),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(height: 20),
                Column(
                  children: [
                    const PochtaLogoIcon(size: 112),
                    const SizedBox(height: 28),
                    const Text(
                      'Pochta',
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Твои люди. Твои сообщения.\nТвой мир.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.4,
                        color: Color(0xFFCBD5E1),
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    GestureDetector(
                      onTap: onLoginSuccess,
                      child: Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFAA00), Color(0xFFFF6B00)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF7A00).withOpacity(0.45),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Начать',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: onLoginSuccess,
                      child: Container(
                        width: double.infinity,
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(26),
                          color: Colors.white.withOpacity(0.08),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.18),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Войти',
                          style: TextStyle(
                            color: Color(0xFF93C5FD),
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PochtaLogoIcon extends StatelessWidget {
  final double size;
  const PochtaLogoIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF0F296E)],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.5),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.64,
          height: size * 0.46,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size * 0.08),
          ),
          child: CustomPaint(
            painter: _EnvelopeFlapPainter(),
          ),
        ),
      ),
    );
  }
}

class _EnvelopeFlapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFB703), Color(0xFFFF6B00)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.6));

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height * 0.56)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// МОДЕЛИ ДАННЫХ ЧАТОВ И СООБЩЕНИЙ
// ============================================================================
class ChatMessage {
  final String text;
  final String time;
  final bool isMe;
  final bool isVoice;
  final String? voiceDuration;
  final bool isPhoto;
  final List<String> reactions;

  ChatMessage({
    required this.text,
    required this.time,
    required this.isMe,
    this.isVoice = false,
    this.voiceDuration,
    this.isPhoto = false,
    this.reactions = const [],
  });
}

class ChatThread {
  final String id;
  final String name;
  final String status;
  final bool isOnline;
  final List<Color> avatarGradient;
  int unreadCount;
  final List<ChatMessage> messages;

  ChatThread({
    required this.id,
    required this.name,
    required this.status,
    required this.isOnline,
    required this.avatarGradient,
    this.unreadCount = 0,
    required this.messages,
  });
}

// ============================================================================
// ОСНОВНАЯ ОБОЛОЧКА С ПЛАВАЮЩЕЙ ПАНЕЛЬЮ LIQUID GLASS (iOS)
// ============================================================================
class MainNavigationShell extends StatefulWidget {
  final bool isDarkTheme;
  final ValueChanged<bool> onThemeChanged;
  final String userName;
  final String userPhone;
  final String userUsername;
  final String userBio;
  final int avatarColorIndex;
  final Function({String? name, String? username, String? bio, int? avatarIndex})
      onUpdateProfile;
  final VoidCallback onLogout;

  const MainNavigationShell({
    super.key,
    required this.isDarkTheme,
    required this.onThemeChanged,
    required this.userName,
    required this.userPhone,
    required this.userUsername,
    required this.userBio,
    required this.avatarColorIndex,
    required this.onUpdateProfile,
    required this.onLogout,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;

  late List<ChatThread> _chats;

  @override
  void initState() {
    super.initState();
    _chats = [
      ChatThread(
        id: 'alina',
        name: 'Алина ❤️',
        status: 'Онлайн',
        isOnline: true,
        avatarGradient: const [Color(0xFFF43F5E), Color(0xFFFB923C)],
        unreadCount: 2,
        messages: [
          ChatMessage(text: 'Я скучаю по тебе...', time: '21:40', isMe: false),
          ChatMessage(text: 'Я тоже', time: '21:42', isMe: true),
          ChatMessage(text: 'Скоро увидимся?', time: '21:43', isMe: false),
          ChatMessage(text: 'Обязательно', time: '21:45', isMe: true),
          ChatMessage(
            text: 'Вечерний город',
            time: '21:47',
            isMe: false,
            isPhoto: true,
            reactions: ['❤️', '❤️'],
          ),
          ChatMessage(
            text: 'Голосовое сообщение',
            time: '21:48',
            isMe: false,
            isVoice: true,
            voiceDuration: '0:12',
          ),
        ],
      ),
      ChatThread(
        id: 'ruslan',
        name: 'Руслан',
        status: 'Онлайн',
        isOnline: true,
        avatarGradient: const [Color(0xFF2563EB), Color(0xFF38BDF8)],
        unreadCount: 1,
        messages: [
          ChatMessage(text: 'Во сколько собираемся на крыше?', time: '20:30', isMe: true),
          ChatMessage(text: 'Отлично, брат!', time: '20:32', isMe: false),
        ],
      ),
      ChatThread(
        id: 'madina',
        name: 'Мадина',
        status: 'была 15 мин назад',
        isOnline: false,
        avatarGradient: const [Color(0xFF8B5CF6), Color(0xFFD946EF)],
        unreadCount: 0,
        messages: [
          ChatMessage(text: 'Хорошо, спасибо!', time: '19:18', isMe: false),
        ],
      ),
      ChatThread(
        id: 'artur',
        name: 'Артур',
        status: 'был недавно',
        isOnline: false,
        avatarGradient: const [Color(0xFF10B981), Color(0xFF34D399)],
        unreadCount: 0,
        messages: [
          ChatMessage(text: 'Давай встретимся?', time: '17:50', isMe: false),
        ],
      ),
      ChatThread(
        id: 'family',
        name: 'Семья',
        status: '4 участника, 2 онлайн',
        isOnline: true,
        avatarGradient: const [Color(0xFFF59E0B), Color(0xFFEF4444)],
        unreadCount: 0,
        messages: [
          ChatMessage(text: 'Фото', time: '15:27', isMe: false, isPhoto: true),
        ],
      ),
    ];
  }

  void _openChat(ChatThread chat) {
    setState(() {
      chat.unreadCount = 0;
    });
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => ChatConversationScreen(
          chat: chat,
          isDarkTheme: widget.isDarkTheme,
          onMessageSent: () => setState(() {}),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final bgColors = isDark
        ? const [Color(0xFF0A193E), Color(0xFF060B19), Color(0xFF040711)]
        : const [Color(0xFFE2E8F0), Color(0xFFF8FAFC), Color(0xFFF1F5F9)];

    final pages = [
      ChatsListScreen(
        chats: _chats,
        isDarkTheme: isDark,
        onOpenChat: _openChat,
      ),
      ContactsScreen(
        chats: _chats,
        isDarkTheme: isDark,
        onOpenChat: _openChat,
      ),
      CallsScreen(isDarkTheme: isDark),
      ProfileAndSettingsScreen(
        isDarkTheme: isDark,
        onThemeChanged: widget.onThemeChanged,
        userName: widget.userName,
        userPhone: widget.userPhone,
        userUsername: widget.userUsername,
        userBio: widget.userBio,
        avatarColorIndex: widget.avatarColorIndex,
        onUpdateProfile: widget.onUpdateProfile,
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.0, -0.85),
            radius: 1.2,
            colors: bgColors,
          ),
        ),
        child: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(34),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Container(
                height: 68,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF101C36).withOpacity(0.76)
                      : Colors.white.withOpacity(0.86),
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.16)
                        : Colors.black.withOpacity(0.08),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.45 : 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(0, CupertinoIcons.chat_bubble_fill, 'Чаты'),
                    _buildNavItem(1, CupertinoIcons.person_2_fill, 'Контакты'),
                    _buildNavItem(2, CupertinoIcons.phone_fill, 'Звонки'),
                    _buildNavItem(3, CupertinoIcons.person_crop_circle, 'Профиль'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    final isDark = widget.isDarkTheme;
    final activeColor = const Color(0xFFFF9F0A);
    final inactiveColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selectedIndex = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: isSelected
                ? (isDark
                    ? Colors.white.withOpacity(0.12)
                    : const Color(0xFFFF8A00).withOpacity(0.14))
                : Colors.transparent,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: isSelected ? activeColor : inactiveColor,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? activeColor : inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// ВКЛАДКА 1: СПИСОК ЧАТОВ И ИСТОРИИ
// ============================================================================
class ChatsListScreen extends StatefulWidget {
  final List<ChatThread> chats;
  final bool isDarkTheme;
  final ValueChanged<ChatThread> onOpenChat;

  const ChatsListScreen({
    super.key,
    required this.chats,
    required this.isDarkTheme,
    required this.onOpenChat,
  });

  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subTextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    final filteredChats = widget.chats
        .where((c) => c.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Чаты',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                    letterSpacing: -0.5,
                  ),
                ),
                GestureDetector(
                  onTap: () => widget.onOpenChat(widget.chats.first),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: isDark
                          ? Colors.white.withOpacity(0.08)
                          : Colors.black.withOpacity(0.05),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.14)
                            : Colors.black.withOpacity(0.08),
                      ),
                    ),
                    child: const Icon(
                      CupertinoIcons.square_pencil,
                      color: Color(0xFFFF9F0A),
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Поиск
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(21),
                color: isDark
                    ? Colors.white.withOpacity(0.07)
                    : Colors.black.withOpacity(0.05),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.12)
                      : Colors.black.withOpacity(0.08),
                ),
              ),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                style: TextStyle(color: titleColor, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Поиск',
                  hintStyle: TextStyle(color: subTextColor, fontSize: 15),
                  prefixIcon: Icon(CupertinoIcons.search, color: subTextColor, size: 19),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Истории (Stories)
          SizedBox(
            height: 88,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildStoryCircle(
                  label: 'Истории',
                  letter: 'И',
                  isOwn: true,
                  gradient: const [Color(0xFF334155), Color(0xFF1E293B)],
                  textColor: titleColor,
                ),
                ...widget.chats.take(4).map(
                      (c) => _buildStoryCircle(
                        label: c.name.split(' ').first,
                        letter: c.name.characters.first,
                        isOwn: false,
                        gradient: c.avatarGradient,
                        textColor: titleColor,
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Список диалогов
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
              itemCount: filteredChats.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 72,
                color: isDark
                    ? Colors.white.withOpacity(0.08)
                    : Colors.black.withOpacity(0.06),
              ),
              itemBuilder: (context, index) {
                final chat = filteredChats[index];
                final lastMsg = chat.messages.last;
                return InkWell(
                  onTap: () => widget.onOpenChat(chat),
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
                    child: Row(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: chat.avatarGradient),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                chat.name.characters.first,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (chat.isOnline)
                              Positioned(
                                right: 1,
                                bottom: 1,
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF22C55E),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDark
                                          ? const Color(0xFF060B19)
                                          : Colors.white,
                                      width: 2.2,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    chat.name,
                                    style: TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w600,
                                      color: titleColor,
                                    ),
                                  ),
                                  Text(
                                    lastMsg.time,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: subTextColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      lastMsg.isVoice
                                          ? '🎤 Голосовое сообщение (${lastMsg.voiceDuration})'
                                          : (lastMsg.isPhoto ? '🖼 Фото' : lastMsg.text),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        color: subTextColor,
                                      ),
                                    ),
                                  ),
                                  if (chat.unreadCount > 0)
                                    Container(
                                      margin: const EdgeInsets.only(left: 8),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2563EB),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${chat.unreadCount}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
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
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryCircle({
    required String label,
    required String letter,
    required bool isOwn,
    required List<Color> gradient,
    required Color textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isOwn
                      ? null
                      : const LinearGradient(
                          colors: [Color(0xFFFF9F0A), Color(0xFF3B82F6)],
                        ),
                  border: isOwn
                      ? Border.all(color: Colors.grey.withOpacity(0.4), width: 1.5)
                      : null,
                ),
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: gradient),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (isOwn)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2563EB),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 14),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: textColor),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ЭКРАН ПЕРЕПИСКИ (КАК НА ТРЕТЬЕМ IPHONE РЕФЕРЕНСА)
// ============================================================================
class ChatConversationScreen extends StatefulWidget {
  final ChatThread chat;
  final bool isDarkTheme;
  final VoidCallback onMessageSent;

  const ChatConversationScreen({
    super.key,
    required this.chat,
    required this.isDarkTheme,
    required this.onMessageSent,
  });

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isPlayingVoice = false;

  void _sendMessage({bool isVoice = false}) {
    final text = _controller.text.trim();
    if (!isVoice && text.isEmpty) return;

    final now = TimeOfDay.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      widget.chat.messages.add(
        ChatMessage(
          text: isVoice ? 'Голосовое сообщение' : text,
          time: timeStr,
          isMe: true,
          isVoice: isVoice,
          voiceDuration: isVoice ? '0:05' : null,
        ),
      );
      if (!isVoice) _controller.clear();
    });
    widget.onMessageSent();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF09132B) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(CupertinoIcons.back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: widget.chat.avatarGradient.first,
              child: Text(
                widget.chat.name.characters.first,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.chat.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                Text(
                  widget.chat.status,
                  style: TextStyle(
                    fontSize: 12,
                    color: widget.chat.isOnline ? const Color(0xFF22C55E) : subColor,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(CupertinoIcons.phone, color: subColor),
            onPressed: () => _showCallDialog(context, false),
          ),
          IconButton(
            icon: Icon(CupertinoIcons.video_camera, color: subColor, size: 26),
            onPressed: () => _showCallDialog(context, true),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [Color(0xFF081229), Color(0xFF050A17)]
                : const [Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                itemCount: widget.chat.messages.length,
                itemBuilder: (context, index) {
                  final msg = widget.chat.messages[index];
                  return Align(
                    alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment:
                          msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: msg.isPhoto
                              ? const EdgeInsets.all(6)
                              : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.76,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: msg.isMe
                                ? const LinearGradient(
                                    colors: [Color(0xFFFFAA00), Color(0xFFFF6B00)],
                                  )
                                : null,
                            color: msg.isMe
                                ? null
                                : (isDark
                                    ? const Color(0xFF162447).withOpacity(0.9)
                                    : Colors.white),
                            border: msg.isMe
                                ? null
                                : Border.all(
                                    color: isDark
                                        ? Colors.white.withOpacity(0.1)
                                        : Colors.black.withOpacity(0.06),
                                  ),
                          ),
                          child: msg.isPhoto
                              ? _buildPhotoCard(msg, textColor)
                              : (msg.isVoice
                                  ? _buildVoiceBubble(msg, textColor)
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            msg.text,
                                            style: TextStyle(
                                              fontSize: 15.5,
                                              color: msg.isMe ? Colors.white : textColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          msg.time,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: msg.isMe
                                                ? Colors.white.withOpacity(0.85)
                                                : subColor,
                                          ),
                                        ),
                                        if (msg.isMe) ...[
                                          const SizedBox(width: 3),
                                          const Icon(
                                            Icons.done_all,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                        ],
                                      ],
                                    )),
                        ),
                        if (msg.reactions.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4, left: 6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1E293B)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                msg.reactions.join(' '),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Поле ввода сообщения
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(CupertinoIcons.paperclip, color: subColor),
                      onPressed: () {},
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF111D3A)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withOpacity(0.12)
                                : Colors.black.withOpacity(0.08),
                          ),
                        ),
                        child: TextField(
                          controller: _controller,
                          style: TextStyle(color: textColor, fontSize: 15),
                          decoration: InputDecoration(
                            hintText: 'Сообщение...',
                            hintStyle: TextStyle(color: subColor),
                            border: InputBorder.none,
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _sendMessage(),
                      onLongPress: () => _sendMessage(isVoice: true),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFFFFAA00), Color(0xFFFF6B00)],
                          ),
                        ),
                        child: const Icon(
                          CupertinoIcons.paperplane_fill,
                          color: Colors.white,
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
      ),
    );
  }

  Widget _buildPhotoCard(ChatMessage msg, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          height: 150,
          width: 230,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF3B82F6)],
            ),
          ),
          alignment: Alignment.bottomRight,
          padding: const EdgeInsets.all(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              msg.time,
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVoiceBubble(ChatMessage msg, Color textColor) {
    return GestureDetector(
      onTap: () => setState(() => _isPlayingVoice = !_isPlayingVoice),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: Color(0xFF2563EB),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isPlayingVoice ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            _isPlayingVoice ? '❚❚❚❚❚❚❚❚❚❚' : 'ı||ı|ı||ı|ı||',
            style: const TextStyle(
              color: Color(0xFF60A5FA),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            msg.voiceDuration ?? '0:12',
            style: TextStyle(color: textColor, fontSize: 12.5),
          ),
        ],
      ),
    );
  }

  void _showCallDialog(BuildContext context, bool isVideo) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(isVideo ? 'Видеозвонок Pochta' : 'Аудиозвонок Pochta'),
        content: Text('Вызов ${widget.chat.name}...\nСоединение защищено сквозным шифрованием.'),
        actions: [
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('Завершить'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ВКЛАДКА 2: КОНТАКТЫ
// ============================================================================
class ContactsScreen extends StatelessWidget {
  final List<ChatThread> chats;
  final bool isDarkTheme;
  final ValueChanged<ChatThread> onOpenChat;

  const ContactsScreen({
    super.key,
    required this.chats,
    required this.isDarkTheme,
    required this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDarkTheme ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDarkTheme ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: Text(
              'Контакты',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: chats.length,
              itemBuilder: (context, index) {
                final contact = chats[index];
                return ListTile(
                  onTap: () => onOpenChat(contact),
                  leading: CircleAvatar(
                    backgroundColor: contact.avatarGradient.first,
                    child: Text(
                      contact.name.characters.first,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(
                    contact.name,
                    style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    contact.status,
                    style: TextStyle(
                      color: contact.isOnline ? const Color(0xFF22C55E) : subColor,
                    ),
                  ),
                  trailing: const Icon(
                    CupertinoIcons.chat_bubble_text,
                    color: Color(0xFFFF9F0A),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ВКЛАДКА 3: ЗВОНКИ
// ============================================================================
class CallsScreen extends StatelessWidget {
  final bool isDarkTheme;
  const CallsScreen({super.key, required this.isDarkTheme});

  @override
  Widget build(BuildContext context) {
    final textColor = isDarkTheme ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDarkTheme ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    final calls = [
      ('Алина ❤️', 'Входящий • 21:10', false),
      ('Руслан', 'Исходящий • Вчера', false),
      ('Артур', 'Пропущенный • 7 дек.', true),
    ];

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: Text(
              'Звонки',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: calls.length,
              itemBuilder: (context, index) {
                final item = calls[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF1D4ED8),
                    child: Text(
                      item.$1.characters.first,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(
                    item.$1,
                    style: TextStyle(
                      color: item.$3 ? const Color(0xFFEF4444) : textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(item.$2, style: TextStyle(color: subColor)),
                  trailing: const Icon(
                    CupertinoIcons.phone_fill,
                    color: Color(0xFF22C55E),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ВКЛАДКА 4: ПРОФИЛЬ И ПОЛНЫЕ НАСТРОЙКИ В СТИЛЕ TELEGRAM
// ============================================================================
class ProfileAndSettingsScreen extends StatefulWidget {
  final bool isDarkTheme;
  final ValueChanged<bool> onThemeChanged;
  final String userName;
  final String userPhone;
  final String userUsername;
  final String userBio;
  final int avatarColorIndex;
  final Function({String? name, String? username, String? bio, int? avatarIndex})
      onUpdateProfile;
  final VoidCallback onLogout;

  const ProfileAndSettingsScreen({
    super.key,
    required this.isDarkTheme,
    required this.onThemeChanged,
    required this.userName,
    required this.userPhone,
    required this.userUsername,
    required this.userBio,
    required this.avatarColorIndex,
    required this.onUpdateProfile,
    required this.onLogout,
  });

  @override
  State<ProfileAndSettingsScreen> createState() =>
      _ProfileAndSettingsScreenState();
}

class _ProfileAndSettingsScreenState extends State<ProfileAndSettingsScreen> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _onlineStatusVisible = true;
  bool _passcodeEnabled = false;
  double _cacheSizeMb = 148.4;
  String _selectedLanguage = 'Русский';

  final List<List<Color>> _avatarGradients = const [
    [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
    [Color(0xFFFF8A00), Color(0xFFEF4444)],
    [Color(0xFF059669), Color(0xFF10B981)],
    [Color(0xFF7C3AED), Color(0xFFEC4899)],
  ];

  void _openEditProfileSheet() {
    final nameCtrl = TextEditingController(text: widget.userName);
    final userCtrl = TextEditingController(text: widget.userUsername);
    final bioCtrl = TextEditingController(text: widget.userBio);
    final isDark = widget.isDarkTheme;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Редактировать профиль',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              style: TextStyle(color: textColor),
              decoration: const InputDecoration(labelText: 'Имя'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: userCtrl,
              style: TextStyle(color: textColor),
              decoration: const InputDecoration(labelText: 'Имя пользователя'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: bioCtrl,
              style: TextStyle(color: textColor),
              decoration: const InputDecoration(labelText: 'О себе'),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8A00),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  widget.onUpdateProfile(
                    name: nameCtrl.text.trim(),
                    username: userCtrl.text.trim(),
                    bio: bioCtrl.text.trim(),
                  );
                  Navigator.pop(ctx);
                },
                child: const Text(
                  'Сохранить',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
    final cardColor = isDark
        ? const Color(0xFF101C36).withOpacity(0.78)
        : Colors.white;
    final borderColor = isDark
        ? Colors.white.withOpacity(0.12)
        : Colors.black.withOpacity(0.08);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Профиль',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              TextButton(
                onPressed: _openEditProfileSheet,
                child: const Text(
                  'Изм.',
                  style: TextStyle(
                    color: Color(0xFFFF9F0A),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Карточка профиля пользователя (как в правом блоке референса)
          GestureDetector(
            onTap: _openEditProfileSheet,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      final nextIdx =
                          (widget.avatarColorIndex + 1) % _avatarGradients.length;
                      widget.onUpdateProfile(avatarIndex: nextIdx);
                    },
                    child: Stack(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: _avatarGradients[widget.avatarColorIndex],
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            widget.userName.isNotEmpty
                                ? widget.userName.characters.first
                                : 'И',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.5),
                            ),
                            child: const Icon(
                              CupertinoIcons.camera_fill,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.userName,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF22C55E),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Онлайн',
                              style: TextStyle(
                                color: Color(0xFF22C55E),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.userPhone} • ${widget.userUsername}',
                          style: TextStyle(fontSize: 12.5, color: subColor),
                        ),
                      ],
                    ),
                  ),
                  Icon(CupertinoIcons.chevron_forward, color: subColor, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Переключатель Тёмная тема (как в правом нижнем углу референса)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D4ED8).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    CupertinoIcons.moon_fill,
                    color: Color(0xFF60A5FA),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Тёмная тема',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                ),
                CupertinoSwitch(
                  value: widget.isDarkTheme,
                  activeTrackColor: const Color(0xFF2563EB),
                  onChanged: widget.onThemeChanged,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Основные настройки Telegram
          _buildSettingsGroup(
            cardColor: cardColor,
            borderColor: borderColor,
            children: [
              _buildSettingsTile(
                icon: CupertinoIcons.bookmark_fill,
                iconBg: const Color(0xFF2563EB),
                title: 'Избранное',
                textColor: textColor,
                subColor: subColor,
                onTap: () => _showInfoSheet('Избранное', 'Облачное хранилище ваших заметок, файлов и пересланных сообщений Pochta.'),
              ),
              _buildSettingsTile(
                icon: CupertinoIcons.bell_fill,
                iconBg: const Color(0xFFEF4444),
                title: 'Уведомления и звуки',
                textColor: textColor,
                subColor: subColor,
                onTap: _openNotificationsSettings,
              ),
              _buildSettingsTile(
                icon: CupertinoIcons.lock_fill,
                iconBg: const Color(0xFF64748B),
                title: 'Конфиденциальность',
                textColor: textColor,
                subColor: subColor,
                onTap: _openPrivacySettings,
              ),
              _buildSettingsTile(
                icon: CupertinoIcons.chart_pie_fill,
                iconBg: const Color(0xFF10B981),
                title: 'Данные и память',
                trailingText: '${_cacheSizeMb.toStringAsFixed(1)} МБ',
                textColor: textColor,
                subColor: subColor,
                onTap: _openStorageSettings,
              ),
              _buildSettingsTile(
                icon: CupertinoIcons.paintbrush_fill,
                iconBg: const Color(0xFF06B6D4),
                title: 'Оформление',
                trailingText: isDark ? 'OLED Ночь' : 'Светлая',
                textColor: textColor,
                subColor: subColor,
                onTap: () => widget.onThemeChanged(!widget.isDarkTheme),
              ),
              _buildSettingsTile(
                icon: CupertinoIcons.device_laptop,
                iconBg: const Color(0xFFF59E0B),
                title: 'Устройства',
                trailingText: '2 активных',
                textColor: textColor,
                subColor: subColor,
                onTap: () => _showInfoSheet('Активные сеансы', '1. iPhone (Текущее устройство • Онлайн)\n2. Pochta Desktop macOS • Москва'),
              ),
              _buildSettingsTile(
                icon: CupertinoIcons.globe,
                iconBg: const Color(0xFF8B5CF6),
                title: 'Язык',
                trailingText: _selectedLanguage,
                textColor: textColor,
                subColor: subColor,
                isLast: true,
                onTap: () {
                  setState(() {
                    _selectedLanguage =
                        _selectedLanguage == 'Русский' ? 'English' : 'Русский';
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Выход из аккаунта
          GestureDetector(
            onTap: widget.onLogout,
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Выйти из аккаунта',
                style: TextStyle(
                  color: Color(0xFFEF4444),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsGroup({
    required Color cardColor,
    required Color borderColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color iconBg,
    required String title,
    String? trailingText,
    required Color textColor,
    required Color subColor,
    bool isLast = false,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 17),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (trailingText != null)
                Text(
                  trailingText,
                  style: TextStyle(fontSize: 14, color: subColor),
                ),
              const SizedBox(width: 6),
              Icon(CupertinoIcons.chevron_forward, size: 17, color: subColor),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            indent: 60,
            color: subColor.withOpacity(0.18),
          ),
      ],
    );
  }

  void _openNotificationsSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor:
          widget.isDarkTheme ? const Color(0xFF0F172A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final txtColor =
              widget.isDarkTheme ? Colors.white : const Color(0xFF0F172A);
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Уведомления и звуки',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: txtColor,
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: Text('Push-уведомления', style: TextStyle(color: txtColor)),
                  value: _notificationsEnabled,
                  onChanged: (v) {
                    setState(() => _notificationsEnabled = v);
                    setModalState(() {});
                  },
                ),
                SwitchListTile(
                  title: Text('Звуки в приложении', style: TextStyle(color: txtColor)),
                  value: _soundEnabled,
                  onChanged: (v) {
                    setState(() => _soundEnabled = v);
                    setModalState(() {});
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openPrivacySettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor:
          widget.isDarkTheme ? const Color(0xFF0F172A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final txtColor =
              widget.isDarkTheme ? Colors.white : const Color(0xFF0F172A);
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Конфиденциальность',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: txtColor,
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: Text('Показывать статус «Онлайн»',
                      style: TextStyle(color: txtColor)),
                  value: _onlineStatusVisible,
                  onChanged: (v) {
                    setState(() => _onlineStatusVisible = v);
                    setModalState(() {});
                  },
                ),
                SwitchListTile(
                  title: Text('Код-пароль и Face ID',
                      style: TextStyle(color: txtColor)),
                  value: _passcodeEnabled,
                  onChanged: (v) {
                    setState(() => _passcodeEnabled = v);
                    setModalState(() {});
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openStorageSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor:
          widget.isDarkTheme ? const Color(0xFF0F172A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final txtColor =
            widget.isDarkTheme ? Colors.white : const Color(0xFF0F172A);
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Данные и память',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: txtColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Занято кэшем медиа: ${_cacheSizeMb.toStringAsFixed(1)} МБ',
                style: TextStyle(color: txtColor),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                  ),
                  onPressed: () {
                    setState(() => _cacheSizeMb = 0.0);
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    'Очистить кэш',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showInfoSheet(String title, String body) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(title),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(body),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }
}
