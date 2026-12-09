import 'dart:async';
import 'dart:math' as math;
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
  bool _isAuthorized = false;
  String _userName = 'Ильяс';
  String _userPhone = '+7 (999) 842-19-03';
  String _userAbout = 'На связи в Pochta';
  int _avatarIndex = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pochta',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: _isDarkTheme ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor:
            _isDarkTheme ? const Color(0xFF0A0D14) : const Color(0xFFF3F4F6),
        primaryColor: const Color(0xFFFF9500),
        fontFamily: '.SF Pro Text',
      ),
      home: _isAuthorized
          ? PochtaHomeShell(
              isDarkTheme: _isDarkTheme,
              onToggleTheme: (val) => setState(() => _isDarkTheme = val),
              userName: _userName,
              userPhone: _userPhone,
              userAbout: _userAbout,
              avatarIndex: _avatarIndex,
              onUpdateProfile: ({String? name, String? about, int? avatar}) {
                setState(() {
                  if (name != null && name.isNotEmpty) _userName = name;
                  if (about != null && about.isNotEmpty) _userAbout = about;
                  if (avatar != null) _avatarIndex = avatar;
                });
              },
              onLogout: () => setState(() => _isAuthorized = false),
            )
          : PochtaWelcomeScreen(
              onEnter: () => setState(() => _isAuthorized = true),
            ),
    );
  }
}

// ============================================================================
// ЭКРАН 1: ПРИВЕТСТВИЕ POCHTA
// ============================================================================
class PochtaWelcomeScreen extends StatelessWidget {
  final VoidCallback onEnter;

  const PochtaWelcomeScreen({super.key, required this.onEnter});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090C12),
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _WelcomeWavesPainter()),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  const PochtaEnvelopeBadge(size: 112),
                  const SizedBox(height: 24),
                  const Text(
                    'Pochta',
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Твои люди. Твои сообщения.\nТвой мир.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.5,
                      height: 1.38,
                      color: Color(0xFFD1D5DB),
                    ),
                  ),
                  const Spacer(flex: 4),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9500),
                        elevation: 10,
                        shadowColor: const Color(0xFFFF9500).withOpacity(0.45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(27),
                        ),
                      ),
                      onPressed: onEnter,
                      child: const Text(
                        'Начать',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: onEnter,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                      child: Text(
                        'Войти',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4F8EF7),
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFF4F8EF7),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeWavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final topBluePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF1D4ED8).withOpacity(0.38),
          const Color(0xFF090C12).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.55));

    final topPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.35)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.48,
        0,
        size.height * 0.28,
      )
      ..close();
    canvas.drawPath(topPath, topBluePaint);

    final orangeWavePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          const Color(0xFF1E3A8A).withOpacity(0.32),
          const Color(0xFFFF8A00).withOpacity(0.78),
          const Color(0xFFFF6B00).withOpacity(0.88),
        ],
      ).createShader(
        Rect.fromLTWH(0, size.height * 0.52, size.width, size.height * 0.25),
      );

    final wavePath = Path()
      ..moveTo(0, size.height * 0.66)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.54,
        size.width * 0.68,
        size.height * 0.72,
        size.width,
        size.height * 0.56,
      )
      ..lineTo(size.width, size.height * 0.72)
      ..cubicTo(
        size.width * 0.65,
        size.height * 0.80,
        size.width * 0.30,
        size.height * 0.65,
        0,
        size.height * 0.74,
      )
      ..close();
    canvas.drawPath(wavePath, orangeWavePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PochtaEnvelopeBadge extends StatelessWidget {
  final double size;
  const PochtaEnvelopeBadge({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 0.74,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(size * 0.16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.55),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.16),
        child: CustomPaint(painter: _Envelope3DPainter()),
      ),
    );
  }
}

class _Envelope3DPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bottomFold = Paint()..color = const Color(0xFFD1D5DB);
    final bottomPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.5, size.height * 0.45)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(bottomPath, bottomFold);

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final shadowPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.5, size.height * 0.58)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(shadowPath, shadowPaint);

    final flapPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFB703), Color(0xFFFF8500)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.6));

    final flapPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.5, size.height * 0.53)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(flapPath, flapPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// МОДЕЛИ ДАННЫХ (АРХИТЕКТУРА WHATSAPP)
// ============================================================================
enum MessageType { text, stickerHeartEnvelope, voice, photo }

class WaMessage {
  final String id;
  final String text;
  final String time;
  final bool isMe;
  final bool isRead;
  final MessageType type;
  final String? duration;

  WaMessage({
    required this.id,
    required this.text,
    required this.time,
    required this.isMe,
    this.isRead = true,
    this.type = MessageType.text,
    this.duration,
  });
}

class WaChat {
  final String id;
  final String name;
  final String phone;
  final String subtitle;
  final bool isOnline;
  final bool isGroup;
  bool isMuted;
  bool isPinned;
  int unreadCount;
  final List<Color> avatarColors;
  final String storyText;
  final List<WaMessage> messages;

  WaChat({
    required this.id,
    required this.name,
    required this.phone,
    required this.subtitle,
    required this.isOnline,
    this.isGroup = false,
    this.isMuted = false,
    this.isPinned = false,
    this.unreadCount = 0,
    required this.avatarColors,
    required this.storyText,
    required this.messages,
  });
}

class WaCallRecord {
  final String name;
  final String time;
  final bool isIncoming;
  final bool isMissed;
  final bool isVideo;
  final List<Color> avatarColors;

  WaCallRecord({
    required this.name,
    required this.time,
    required this.isIncoming,
    required this.isMissed,
    required this.isVideo,
    required this.avatarColors,
  });
}

// ============================================================================
// ОСНОВНОЙ КОНТЕЙНЕР С ПЛАВАЮЩЕЙ LIQUID GLASS ПАНЕЛЬЮ
// ============================================================================
class PochtaHomeShell extends StatefulWidget {
  final bool isDarkTheme;
  final ValueChanged<bool> onToggleTheme;
  final String userName;
  final String userPhone;
  final String userAbout;
  final int avatarIndex;
  final Function({String? name, String? about, int? avatar}) onUpdateProfile;
  final VoidCallback onLogout;

  const PochtaHomeShell({
    super.key,
    required this.isDarkTheme,
    required this.onToggleTheme,
    required this.userName,
    required this.userPhone,
    required this.userAbout,
    required this.avatarIndex,
    required this.onUpdateProfile,
    required this.onLogout,
  });

  @override
  State<PochtaHomeShell> createState() => _PochtaHomeShellState();
}

class _PochtaHomeShellState extends State<PochtaHomeShell> {
  int _tabIndex = 0;
  late List<WaChat> _chats;
  late List<WaCallRecord> _calls;

  @override
  void initState() {
    super.initState();
    _chats = [
      WaChat(
        id: 'alina',
        name: 'Алина ❤️',
        phone: '+7 (916) 540-11-22',
        subtitle: 'Онлайн',
        isOnline: true,
        isPinned: true,
        unreadCount: 2,
        avatarColors: const [Color(0xFFEC4899), Color(0xFFF97316)],
        storyText: 'Вечерняя прогулка по центру ✨',
        messages: [
          WaMessage(
            id: '1',
            text: 'Я скучаю по тебе...',
            time: '21:40',
            isMe: false,
          ),
          WaMessage(
            id: '2',
            text: 'Я тоже ❤️',
            time: '21:42',
            isMe: true,
            isRead: true,
          ),
          WaMessage(
            id: '3',
            text: 'Скоро увидимся?',
            time: '21:43',
            isMe: false,
          ),
          WaMessage(
            id: '4',
            text: 'Голосовое сообщение',
            time: '21:44',
            isMe: false,
            type: MessageType.voice,
            duration: '0:12',
          ),
          WaMessage(
            id: '5',
            text: 'Обязательно ❤️',
            time: '21:45',
            isMe: true,
            isRead: true,
          ),
          WaMessage(
            id: '6',
            text: 'Стикер Pochta',
            time: '21:46',
            isMe: false,
            type: MessageType.stickerHeartEnvelope,
          ),
        ],
      ),
      WaChat(
        id: 'ruslan',
        name: 'Руслан',
        phone: '+7 (925) 310-88-44',
        subtitle: 'Онлайн',
        isOnline: true,
        unreadCount: 1,
        avatarColors: const [Color(0xFF2563EB), Color(0xFF06B6D4)],
        storyText: 'Тренировка закончена 💪',
        messages: [
          WaMessage(
            id: 'r1',
            text: 'Во сколько сегодня встречаемся?',
            time: '20:28',
            isMe: true,
          ),
          WaMessage(
            id: 'r2',
            text: 'Отлично, брат!',
            time: '20:32',
            isMe: false,
          ),
        ],
      ),
      WaChat(
        id: 'madina',
        name: 'Мадина',
        phone: '+7 (903) 712-45-90',
        subtitle: 'была сегодня в 19:20',
        isOnline: false,
        unreadCount: 0,
        avatarColors: const [Color(0xFFA855F7), Color(0xFFEC4899)],
        storyText: 'Новый кофе на районе ☕️',
        messages: [
          WaMessage(
            id: 'm1',
            text: 'Хорошо, спасибо!',
            time: '19:18',
            isMe: false,
          ),
        ],
      ),
      WaChat(
        id: 'artur',
        name: 'Артур',
        phone: '+7 (985) 201-67-12',
        subtitle: 'был сегодня в 18:05',
        isOnline: false,
        unreadCount: 0,
        avatarColors: const [Color(0xFF10B981), Color(0xFF3B82F6)],
        storyText: 'Ночной закат над городом 🌇',
        messages: [
          WaMessage(
            id: 'a1',
            text: 'Давай встретимся?',
            time: '17:50',
            isMe: false,
          ),
        ],
      ),
      WaChat(
        id: 'family',
        name: 'Семья',
        phone: 'Групповой чат • 5 участников',
        subtitle: 'Вы, Мама, Папа, Алина, Руслан',
        isOnline: true,
        isGroup: true,
        isMuted: true,
        unreadCount: 0,
        avatarColors: const [Color(0xFFF59E0B), Color(0xFFEF4444)],
        storyText: 'Семейные выходные',
        messages: [
          WaMessage(
            id: 'f1',
            text: 'Фото',
            time: '15:27',
            isMe: false,
            type: MessageType.photo,
          ),
        ],
      ),
    ];

    _calls = [
      WaCallRecord(
        name: 'Алина ❤️',
        time: 'Сегодня, 21:15',
        isIncoming: true,
        isMissed: false,
        isVideo: true,
        avatarColors: const [Color(0xFFEC4899), Color(0xFFF97316)],
      ),
      WaCallRecord(
        name: 'Руслан',
        time: 'Вчера, 19:40',
        isIncoming: false,
        isMissed: false,
        isVideo: false,
        avatarColors: const [Color(0xFF2563EB), Color(0xFF06B6D4)],
      ),
      WaCallRecord(
        name: 'Артур',
        time: '7 декабря, 16:12',
        isIncoming: true,
        isMissed: true,
        isVideo: false,
        avatarColors: const [Color(0xFF10B981), Color(0xFF3B82F6)],
      ),
    ];
  }

  void _openChatScreen(WaChat chat) {
    setState(() => chat.unreadCount = 0);
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => PochtaChatDetailScreen(
          chat: chat,
          isDarkTheme: widget.isDarkTheme,
          onChatUpdated: () => setState(() {}),
          onAddCall: (isVideo) {
            setState(() {
              _calls.insert(
                0,
                WaCallRecord(
                  name: chat.name,
                  time: 'Только что',
                  isIncoming: false,
                  isMissed: false,
                  isVideo: isVideo,
                  avatarColors: chat.avatarColors,
                ),
              );
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final bg = isDark ? const Color(0xFF0A0D14) : const Color(0xFFF3F4F6);

    final screens = [
      WaChatsTab(
        chats: _chats,
        isDarkTheme: isDark,
        userName: widget.userName,
        onOpenChat: _openChatScreen,
        onToggleMute: (chat) => setState(() => chat.isMuted = !chat.isMuted),
        onTogglePin: (chat) => setState(() => chat.isPinned = !chat.isPinned),
        onDeleteChat: (chat) => setState(() => _chats.remove(chat)),
      ),
      WaContactsTab(
        chats: _chats,
        isDarkTheme: isDark,
        onOpenChat: _openChatScreen,
        onCreateNewChat: (name, phone) {
          final newChat = WaChat(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: name,
            phone: phone,
            subtitle: 'Онлайн',
            isOnline: true,
            avatarColors: const [Color(0xFFFF9500), Color(0xFFEF4444)],
            storyText: 'Привет! Я теперь в Pochta',
            messages: [
              WaMessage(
                id: 'init',
                text: 'Привет! Теперь мы на связи в Pochta 👋',
                time: 'Сейчас',
                isMe: true,
              ),
            ],
          );
          setState(() => _chats.insert(0, newChat));
          _openChatScreen(newChat);
        },
      ),
      WaCallsTab(
        calls: _calls,
        isDarkTheme: isDark,
        onCallTap: (record) {
          showCupertinoDialog(
            context: context,
            builder: (_) => CupertinoAlertDialog(
              title: Text(record.isVideo ? 'Видеозвонок Pochta' : 'Звонок Pochta'),
              content: Text('Вызов ${record.name}...'),
              actions: [
                CupertinoDialogAction(
                  isDestructiveAction: true,
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Сбросить'),
                ),
              ],
            ),
          );
        },
      ),
      WaProfileSettingsTab(
        isDarkTheme: isDark,
        onToggleTheme: widget.onToggleTheme,
        userName: widget.userName,
        userPhone: widget.userPhone,
        userAbout: widget.userAbout,
        avatarIndex: widget.avatarIndex,
        onUpdateProfile: widget.onUpdateProfile,
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: bg,
      body: IndexedStack(
        index: _tabIndex,
        children: screens,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF141923).withOpacity(0.84)
                      : Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.12)
                        : Colors.black.withOpacity(0.08),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _navButton(
                      index: 0,
                      icon: CupertinoIcons.chat_bubble_fill,
                      outlinedIcon: CupertinoIcons.chat_bubble,
                      label: 'Чаты',
                      badge: _chats.fold<int>(0, (sum, c) => sum + c.unreadCount),
                    ),
                    _navButton(
                      index: 1,
                      icon: CupertinoIcons.person_2_fill,
                      outlinedIcon: CupertinoIcons.person_2,
                      label: 'Контакты',
                    ),
                    _navButton(
                      index: 2,
                      icon: CupertinoIcons.phone_fill,
                      outlinedIcon: CupertinoIcons.phone,
                      label: 'Звонки',
                    ),
                    _navButton(
                      index: 3,
                      icon: CupertinoIcons.person_crop_circle_fill,
                      outlinedIcon: CupertinoIcons.person_crop_circle,
                      label: 'Профиль',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navButton({
    required int index,
    required IconData icon,
    required IconData outlinedIcon,
    required String label,
    int badge = 0,
  }) {
    final active = _tabIndex == index;
    const orange = Color(0xFFFF9500);
    final inactiveColor = widget.isDarkTheme
        ? const Color(0xFF8E95A2)
        : const Color(0xFF4B5563);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _tabIndex = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: active
                ? (widget.isDarkTheme
                    ? Colors.white.withOpacity(0.1)
                    : const Color(0xFFFF9500).withOpacity(0.14))
                : Colors.transparent,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    active ? icon : outlinedIcon,
                    color: active ? orange : inactiveColor,
                    size: 22,
                  ),
                  if (badge > 0)
                    Positioned(
                      right: -8,
                      top: -3,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$badge',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: active ? orange : inactiveColor,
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
// ВКЛАДКА 1: ЧАТЫ С ФИЛЬТРАМИ WHATSAPP (ВСЕ / ЛИЧНЫЕ / ГРУППЫ / НЕПРОЧИТАННЫЕ)
// ============================================================================
class WaChatsTab extends StatefulWidget {
  final List<WaChat> chats;
  final bool isDarkTheme;
  final String userName;
  final ValueChanged<WaChat> onOpenChat;
  final ValueChanged<WaChat> onToggleMute;
  final ValueChanged<WaChat> onTogglePin;
  final ValueChanged<WaChat> onDeleteChat;

  const WaChatsTab({
    super.key,
    required this.chats,
    required this.isDarkTheme,
    required this.userName,
    required this.onOpenChat,
    required this.onToggleMute,
    required this.onTogglePin,
    required this.onDeleteChat,
  });

  @override
  State<WaChatsTab> createState() => _WaChatsTabState();
}

class _WaChatsTabState extends State<WaChatsTab> {
  String _query = '';
  int _filterIndex = 0; // 0: Все, 1: Личные, 2: Группы, 3: Непрочитанные

  void _openStoryViewer(String author, String text, List<Color> colors) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (_, __, ___) => _StoryViewerModal(
          author: author,
          text: text,
          colors: colors,
        ),
      ),
    );
  }

  void _showChatContextActions(WaChat chat) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => CupertinoActionSheet(
        title: Text(chat.name),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              widget.onTogglePin(chat);
            },
            child: Text(chat.isPinned ? 'Открепить чат' : 'Закрепить чат'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              widget.onToggleMute(chat);
            },
            child: Text(chat.isMuted ? 'Включить звук' : 'Без звука'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              widget.onDeleteChat(chat);
            },
            child: const Text('Удалить чат'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final subColor = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);
    final searchBg = isDark ? const Color(0xFF1A1F2B) : const Color(0xFFE5E7EB);

    final sortedChats = [...widget.chats]
      ..sort((a, b) => (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0));

    final filtered = sortedChats.where((c) {
      final matchesSearch = c.name.toLowerCase().contains(_query.toLowerCase());
      if (!matchesSearch) return false;
      if (_filterIndex == 1) return !c.isGroup;
      if (_filterIndex == 2) return c.isGroup;
      if (_filterIndex == 3) return c.unreadCount > 0;
      return true;
    }).toList();

    final filters = ['Все', 'Личные', 'Группы', 'Непрочитанные'];

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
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
                  onTap: () {
                    if (widget.chats.isNotEmpty) {
                      widget.onOpenChat(widget.chats.first);
                    }
                  },
                  child: const Icon(
                    CupertinoIcons.square_pencil,
                    color: Color(0xFFFF9500),
                    size: 25,
                  ),
                ),
              ],
            ),
          ),

          // Поле поиска
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: searchBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                onChanged: (val) => setState(() => _query = val),
                style: TextStyle(color: titleColor, fontSize: 15.5),
                decoration: InputDecoration(
                  hintText: 'Поиск',
                  hintStyle: TextStyle(color: subColor, fontSize: 15.5),
                  prefixIcon: Icon(CupertinoIcons.search, color: subColor, size: 19),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 9),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Фильтры-капсулы WhatsApp (Все / Личные / Группы / Непрочитанные)
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final selected = _filterIndex == idx;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _filterIndex = idx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFFFF9500)
                          : (isDark
                              ? const Color(0xFF1A1F2B)
                              : const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      filters[idx],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected
                            ? Colors.black
                            : (isDark ? const Color(0xFFD1D5DB) : const Color(0xFF374151)),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Ряд историй
          SizedBox(
            height: 84,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _storyAvatar(
                  title: 'Истории',
                  letter: widget.userName.characters.first,
                  isOwn: true,
                  colors: const [Color(0xFF374151), Color(0xFF1F2937)],
                  textColor: titleColor,
                  onTap: () => _openStoryViewer(
                    widget.userName,
                    'Моя история в Pochta',
                    const [Color(0xFF1D4ED8), Color(0xFFFF9500)],
                  ),
                ),
                ...widget.chats.take(4).map(
                      (c) => _storyAvatar(
                        title: c.name.split(' ').first,
                        letter: c.name.characters.first,
                        isOwn: false,
                        colors: c.avatarColors,
                        textColor: titleColor,
                        onTap: () => _openStoryViewer(
                          c.name,
                          c.storyText,
                          c.avatarColors,
                        ),
                      ),
                    ),
              ],
            ),
          ),

          Divider(
            height: 1,
            color: isDark
                ? Colors.white.withOpacity(0.07)
                : Colors.black.withOpacity(0.07),
          ),

          // Список диалогов
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 100),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 78,
                color: isDark
                    ? Colors.white.withOpacity(0.06)
                    : Colors.black.withOpacity(0.06),
              ),
              itemBuilder: (context, index) {
                final chat = filtered[index];
                final lastMsg = chat.messages.last;
                final previewText = lastMsg.type == MessageType.stickerHeartEnvelope
                    ? '💌 Стикер Pochta'
                    : (lastMsg.type == MessageType.photo
                        ? 'Фото'
                        : (lastMsg.type == MessageType.voice
                            ? '🎤 Голосовое (${lastMsg.duration})'
                            : lastMsg.text));

                return InkWell(
                  onTap: () => widget.onOpenChat(chat),
                  onLongPress: () => _showChatContextActions(chat),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: chat.avatarColors),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            chat.name.characters.first,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 13),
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
                                      color: subColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  if (lastMsg.isMe) ...[
                                    Icon(
                                      Icons.done_all,
                                      size: 16,
                                      color: lastMsg.isRead
                                          ? const Color(0xFF3B82F6)
                                          : subColor,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Expanded(
                                    child: Text(
                                      previewText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        color: subColor,
                                      ),
                                    ),
                                  ),
                                  if (chat.isMuted)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 6),
                                      child: Icon(
                                        CupertinoIcons.bell_slash,
                                        size: 16,
                                        color: subColor,
                                      ),
                                    ),
                                  if (chat.unreadCount > 0)
                                    Container(
                                      margin: const EdgeInsets.only(left: 8),
                                      width: 21,
                                      height: 21,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF3B82F6),
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '${chat.unreadCount}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.5,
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

  Widget _storyAvatar({
    required String title,
    required String letter,
    required bool isOwn,
    required List<Color> colors,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isOwn
                        ? null
                        : const LinearGradient(
                            colors: [Color(0xFFFF9500), Color(0xFFEC4899)],
                          ),
                    border: isOwn
                        ? Border.all(color: Colors.grey.withOpacity(0.45), width: 1.5)
                        : null,
                  ),
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: colors),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      letter,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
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
                      width: 19,
                      height: 19,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF0A0D14), width: 1.5),
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 13),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: TextStyle(fontSize: 11.5, color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryViewerModal extends StatelessWidget {
  final String author;
  final String text;
  final List<Color> colors;

  const _StoryViewerModal({
    required this.author,
    required this.text,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        author,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'Нажмите на экран, чтобы закрыть',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// ЭКРАН ДИАЛОГА (С ГОЛОСОВОЙ ВОЛНОЙ, ОРАНЖЕВЫМИ ПУЗЫРЯМИ И СТИКЕРОМ-КОНВЕРТОМ)
// ============================================================================
class PochtaChatDetailScreen extends StatefulWidget {
  final WaChat chat;
  final bool isDarkTheme;
  final VoidCallback onChatUpdated;
  final ValueChanged<bool> onAddCall;

  const PochtaChatDetailScreen({
    super.key,
    required this.chat,
    required this.isDarkTheme,
    required this.onChatUpdated,
    required this.onAddCall,
  });

  @override
  State<PochtaChatDetailScreen> createState() => _PochtaChatDetailScreenState();
}

class _PochtaChatDetailScreenState extends State<PochtaChatDetailScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTypingReply = false;
  String? _playingVoiceId;

  String _nowTime() {
    final now = TimeOfDay.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  void _sendMessage({
    String? customText,
    MessageType type = MessageType.text,
    String? duration,
  }) {
    final content = customText ?? _textController.text.trim();
    if (type == MessageType.text && content.isEmpty) return;

    HapticFeedback.lightImpact();
    setState(() {
      widget.chat.messages.add(
        WaMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: content,
          time: _nowTime(),
          isMe: true,
          isRead: true,
          type: type,
          duration: duration,
        ),
      );
      if (type == MessageType.text) _textController.clear();
      _isTypingReply = true;
    });
    widget.onChatUpdated();
    _scrollToBottom();

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      final replies = [
        'Согласна с тобой! ❤️',
        'Супер, скоро спишемся ✨',
        'Уже выхожу!',
        'Класс, отличная идея 👍',
      ];
      final reply = replies[widget.chat.messages.length % replies.length];
      setState(() {
        _isTypingReply = false;
        widget.chat.messages.add(
          WaMessage(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            text: reply,
            time: _nowTime(),
            isMe: false,
          ),
        );
      });
      widget.onChatUpdated();
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final headerBg = isDark ? const Color(0xFF11151E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subColor = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);
    final incomingBubble = isDark ? const Color(0xFF222630) : Colors.white;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0E121A) : const Color(0xFFEAECEF),
      appBar: AppBar(
        backgroundColor: headerBg,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(CupertinoIcons.back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: widget.chat.avatarColors),
              ),
              alignment: Alignment.center,
              child: Text(
                widget.chat.name.characters.first,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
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
                    _isTypingReply ? 'печатает...' : widget.chat.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: _isTypingReply
                          ? const Color(0xFFFF9500)
                          : (widget.chat.isOnline
                              ? const Color(0xFF22C55E)
                              : subColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(CupertinoIcons.phone, color: Color(0xFFFF9500), size: 22),
            onPressed: () {
              widget.onAddCall(false);
              _showCallModal(false);
            },
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.video_camera,
                color: Color(0xFFFF9500), size: 27),
            onPressed: () {
              widget.onAddCall(true);
              _showCallModal(true);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _PochtaWallpaperPainter(isDark: isDark),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  itemCount: widget.chat.messages.length,
                  itemBuilder: (context, index) {
                    final msg = widget.chat.messages[index];

                    if (msg.type == MessageType.stickerHeartEnvelope) {
                      return Align(
                        alignment:
                            msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          child: HeartEnvelopeSticker(),
                        ),
                      );
                    }

                    return Align(
                      alignment:
                          msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: msg.type == MessageType.photo
                            ? const EdgeInsets.all(6)
                            : const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        decoration: BoxDecoration(
                          color: msg.isMe
                              ? const Color(0xFFFF9500)
                              : incomingBubble,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(18),
                            topRight: const Radius.circular(18),
                            bottomLeft: Radius.circular(msg.isMe ? 18 : 4),
                            bottomRight: Radius.circular(msg.isMe ? 4 : 18),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: msg.type == MessageType.photo
                            ? _buildPhotoAttachment(msg.time)
                            : (msg.type == MessageType.voice
                                ? _buildVoiceWaveformRow(msg, textColor, subColor)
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
                                      const SizedBox(width: 7),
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
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ],
                                  )),
                      ),
                    );
                  },
                ),
              ),

              // Панель ввода сообщения
              Container(
                color: headerBg,
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(CupertinoIcons.paperclip, color: subColor, size: 22),
                        onPressed: () => _sendMessage(
                          customText: 'Фото',
                          type: MessageType.photo,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1D222D)
                                : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _textController,
                                  style: TextStyle(color: textColor, fontSize: 15),
                                  decoration: InputDecoration(
                                    hintText: 'Сообщение...',
                                    hintStyle: TextStyle(color: subColor),
                                    border: InputBorder.none,
                                  ),
                                  onSubmitted: (_) => _sendMessage(),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _sendMessage(
                                  customText: 'Стикер Pochta',
                                  type: MessageType.stickerHeartEnvelope,
                                ),
                                child: Icon(
                                  CupertinoIcons.smiley,
                                  color: subColor,
                                  size: 22,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _sendMessage(),
                        onLongPress: () => _sendMessage(
                          customText: 'Голосовое',
                          type: MessageType.voice,
                          duration: '0:07',
                        ),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF9500),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            CupertinoIcons.paperplane_fill,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceWaveformRow(WaMessage msg, Color textColor, Color subColor) {
    final isPlaying = _playingVoiceId == msg.id;
    final barHeights = [8.0, 14.0, 20.0, 11.0, 18.0, 22.0, 9.0, 16.0, 19.0, 12.0, 15.0, 8.0];

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _playingVoiceId = isPlaying ? null : msg.id;
        });
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: msg.isMe ? Colors.white : const Color(0xFFFF9500),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPlaying ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
              size: 15,
              color: msg.isMe ? const Color(0xFFFF9500) : Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Row(
            children: List.generate(barHeights.length, (i) {
              return Container(
                width: 2.6,
                height: barHeights[i],
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: msg.isMe
                      ? Colors.white
                      : (isPlaying && i < 6
                          ? const Color(0xFFFF9500)
                          : textColor.withOpacity(0.65)),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
          const SizedBox(width: 10),
          Text(
            msg.duration ?? '0:12',
            style: TextStyle(
              fontSize: 12,
              color: msg.isMe ? Colors.white : subColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoAttachment(String time) {
    return Container(
      width: 210,
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFFFF9500)],
        ),
      ),
      alignment: Alignment.bottomRight,
      padding: const EdgeInsets.all(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          time,
          style: const TextStyle(color: Colors.white, fontSize: 11),
        ),
      ),
    );
  }

  void _showCallModal(bool isVideo) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(isVideo ? 'Видеозвонок Pochta' : 'Аудиозвонок Pochta'),
        content: Text('Соединение с ${widget.chat.name}...\nСквозное шифрование включено.'),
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
// СТИКЕР-КОНВЕРТ С КРАСНЫМ СЕРДЦЕМ
// ============================================================================
class HeartEnvelopeSticker extends StatelessWidget {
  const HeartEnvelopeSticker({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            left: 6,
            top: 26,
            child: Icon(CupertinoIcons.heart, color: Colors.white70, size: 16),
          ),
          const Positioned(
            right: 8,
            top: 12,
            child: Icon(CupertinoIcons.heart_fill, color: Color(0xFFEF4444), size: 18),
          ),
          const Positioned(
            right: 4,
            bottom: 24,
            child: Icon(CupertinoIcons.heart, color: Colors.white70, size: 15),
          ),
          Transform.rotate(
            angle: -0.14,
            child: Container(
              width: 104,
              height: 74,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF111827), width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(104, 74),
                    painter: _StickerFlapLinesPainter(),
                  ),
                  const Icon(
                    CupertinoIcons.heart_fill,
                    color: Color(0xFFEF4444),
                    size: 32,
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

class _StickerFlapLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF111827)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.5, size.height * 0.52)
      ..lineTo(size.width, 0);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PochtaWallpaperPainter extends CustomPainter {
  final bool isDark;
  _PochtaWallpaperPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.03)
          : Colors.black.withOpacity(0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const step = 76.0;
    for (double y = 20; y < size.height; y += step) {
      for (double x = 16; x < size.width; x += step) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(math.pi / 12);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(0, 0, 26, 18),
            const Radius.circular(3),
          ),
          paint,
        );
        canvas.drawLine(const Offset(0, 0), const Offset(13, 10), paint);
        canvas.drawLine(const Offset(26, 0), const Offset(13, 10), paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// ВКЛАДКА 2: КОНТАКТЫ
// ============================================================================
class WaContactsTab extends StatelessWidget {
  final List<WaChat> chats;
  final bool isDarkTheme;
  final ValueChanged<WaChat> onOpenChat;
  final Function(String name, String phone) onCreateNewChat;

  const WaContactsTab({
    super.key,
    required this.chats,
    required this.isDarkTheme,
    required this.onOpenChat,
    required this.onCreateNewChat,
  });

  void _showAddContactDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: '+7 (999) ');

    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Новый контакт Pochta'),
        content: Column(
          children: [
            const SizedBox(height: 12),
            CupertinoTextField(
              controller: nameCtrl,
              placeholder: 'Имя контакта',
            ),
            const SizedBox(height: 8),
            CupertinoTextField(
              controller: phoneCtrl,
              placeholder: 'Номер телефона',
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                Navigator.pop(context);
                onCreateNewChat(nameCtrl.text.trim(), phoneCtrl.text.trim());
              }
            },
            child: const Text('Создать чат'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = isDarkTheme ? Colors.white : const Color(0xFF111827);
    final subColor = isDarkTheme ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Контакты',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    CupertinoIcons.person_add_solid,
                    color: Color(0xFFFF9500),
                  ),
                  onPressed: () => _showAddContactDialog(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: chats.length,
              itemBuilder: (context, index) {
                final c = chats[index];
                return ListTile(
                  onTap: () => onOpenChat(c),
                  leading: CircleAvatar(
                    backgroundColor: c.avatarColors.first,
                    child: Text(
                      c.name.characters.first,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(
                    c.name,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    c.phone,
                    style: TextStyle(color: subColor),
                  ),
                  trailing: const Icon(
                    CupertinoIcons.chat_bubble_fill,
                    color: Color(0xFFFF9500),
                    size: 20,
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
class WaCallsTab extends StatelessWidget {
  final List<WaCallRecord> calls;
  final bool isDarkTheme;
  final ValueChanged<WaCallRecord> onCallTap;

  const WaCallsTab({
    super.key,
    required this.calls,
    required this.isDarkTheme,
    required this.onCallTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDarkTheme ? Colors.white : const Color(0xFF111827);
    final subColor = isDarkTheme ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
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
              itemCount: calls.length,
              itemBuilder: (context, index) {
                final item = calls[index];
                return ListTile(
                  onTap: () => onCallTap(item),
                  leading: CircleAvatar(
                    backgroundColor: item.avatarColors.first,
                    child: Text(
                      item.name.characters.first,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(
                    item.name,
                    style: TextStyle(
                      color: item.isMissed ? const Color(0xFFEF4444) : textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Row(
                    children: [
                      Icon(
                        item.isIncoming
                            ? CupertinoIcons.arrow_down_left
                            : CupertinoIcons.arrow_up_right,
                        size: 14,
                        color: item.isMissed ? const Color(0xFFEF4444) : subColor,
                      ),
                      const SizedBox(width: 4),
                      Text(item.time, style: TextStyle(color: subColor)),
                    ],
                  ),
                  trailing: Icon(
                    item.isVideo ? CupertinoIcons.video_camera : CupertinoIcons.phone,
                    color: const Color(0xFFFF9500),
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
// ВКЛАДКА 4: ПРОФИЛЬ И НАСТРОЙКИ
// ============================================================================
class WaProfileSettingsTab extends StatefulWidget {
  final bool isDarkTheme;
  final ValueChanged<bool> onToggleTheme;
  final String userName;
  final String userPhone;
  final String userAbout;
  final int avatarIndex;
  final Function({String? name, String? about, int? avatar}) onUpdateProfile;
  final VoidCallback onLogout;

  const WaProfileSettingsTab({
    super.key,
    required this.isDarkTheme,
    required this.onToggleTheme,
    required this.userName,
    required this.userPhone,
    required this.userAbout,
    required this.avatarIndex,
    required this.onUpdateProfile,
    required this.onLogout,
  });

  @override
  State<WaProfileSettingsTab> createState() => _WaProfileSettingsTabState();
}

class _WaProfileSettingsTabState extends State<WaProfileSettingsTab> {
  bool _readReceipts = true;
  bool _notifications = true;
  double _storageMb = 84.2;

  final List<List<Color>> _avatars = const [
    [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
    [Color(0xFFFF9500), Color(0xFFEF4444)],
    [Color(0xFF10B981), Color(0xFF059669)],
  ];

  void _editProfile() {
    final nameCtrl = TextEditingController(text: widget.userName);
    final aboutCtrl = TextEditingController(text: widget.userAbout);
    final isDark = widget.isDarkTheme;
    final txtColor = isDark ? Colors.white : const Color(0xFF111827);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF151A24) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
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
          children: [
            Text(
              'Профиль Pochta',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: txtColor,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameCtrl,
              style: TextStyle(color: txtColor),
              decoration: const InputDecoration(labelText: 'Ваше имя'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: aboutCtrl,
              style: TextStyle(color: txtColor),
              decoration: const InputDecoration(labelText: 'Сведения (статус)'),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF9500),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  widget.onUpdateProfile(
                    name: nameCtrl.text.trim(),
                    about: aboutCtrl.text.trim(),
                  );
                  Navigator.pop(ctx);
                },
                child: const Text(
                  'Сохранить',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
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
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subColor = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);
    final cardColor = isDark ? const Color(0xFF151A24) : Colors.white;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        children: [
          Text(
            'Профиль',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _editProfile,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      widget.onUpdateProfile(
                        avatar: (widget.avatarIndex + 1) % _avatars.length,
                      );
                    },
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: _avatars[widget.avatarIndex].first,
                          child: Text(
                            widget.userName.characters.first,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E),
                              shape: BoxShape.circle,
                              border: Border.all(color: cardColor, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.userName,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Онлайн',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF22C55E),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.userPhone} • ${widget.userAbout}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5, color: subColor),
                        ),
                      ],
                    ),
                  ),
                  Icon(CupertinoIcons.chevron_forward, color: subColor, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(CupertinoIcons.moon_fill, color: Color(0xFFFF9500)),
                const SizedBox(width: 12),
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
                  value: isDark,
                  activeTrackColor: const Color(0xFFFF9500),
                  onChanged: widget.onToggleTheme,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                _waSettingTile(
                  icon: CupertinoIcons.person_crop_circle,
                  color: const Color(0xFF3B82F6),
                  title: 'Аккаунт',
                  textColor: textColor,
                  subColor: subColor,
                  onTap: () => _showAlert('Аккаунт', 'Двухшаговая проверка активна. Номер: ${widget.userPhone}'),
                ),
                _waSettingTile(
                  icon: CupertinoIcons.lock,
                  color: const Color(0xFF06B6D4),
                  title: 'Конфиденциальность',
                  trailing: _readReceipts ? 'Отчёты вкл.' : 'Отчёты выкл.',
                  textColor: textColor,
                  subColor: subColor,
                  onTap: () => setState(() => _readReceipts = !_readReceipts),
                ),
                _waSettingTile(
                  icon: CupertinoIcons.bell,
                  color: const Color(0xFFEF4444),
                  title: 'Уведомления',
                  trailing: _notifications ? 'Вкл.' : 'Выкл.',
                  textColor: textColor,
                  subColor: subColor,
                  onTap: () => setState(() => _notifications = !_notifications),
                ),
                _waSettingTile(
                  icon: CupertinoIcons.circle_grid_3x3,
                  color: const Color(0xFF10B981),
                  title: 'Данные и память',
                  trailing: '${_storageMb.toStringAsFixed(1)} МБ',
                  textColor: textColor,
                  subColor: subColor,
                  onTap: () {
                    setState(() => _storageMb = 0.0);
                    _showAlert('Хранилище очищено', 'Временные медиафайлы Pochta удалены.');
                  },
                ),
                _waSettingTile(
                  icon: CupertinoIcons.desktopcomputer,
                  color: const Color(0xFFFF9500),
                  title: 'Связанные устройства',
                  trailing: '1 активное',
                  textColor: textColor,
                  subColor: subColor,
                  isLast: true,
                  onTap: () => _showAlert('Связанные устройства', 'Pochta Desktop macOS — активно сейчас.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: widget.onLogout,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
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

  Widget _waSettingTile({
    required IconData icon,
    required Color color,
    required String title,
    String? trailing,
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
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withOpacity(0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          title: Text(
            title,
            style: TextStyle(color: textColor, fontSize: 15.5),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (trailing != null)
                Text(trailing, style: TextStyle(color: subColor, fontSize: 13.5)),
              const SizedBox(width: 4),
              Icon(CupertinoIcons.chevron_forward, color: subColor, size: 16),
            ],
          ),
        ),
        if (!isLast)
          Divider(height: 1, indent: 58, color: subColor.withOpacity(0.18)),
      ],
    );
  }

  void _showAlert(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(title),
        content: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(message),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('ОК'),
          ),
        ],
      ),
    );
  }
}
