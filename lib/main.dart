import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ВСТАВЬ СВОИ КЛЮЧИ ИЗ SUPABASE (Project Settings -> Data API) ДЛЯ РЕАЛЬНОЙ СЕТИ:
const String kSupabaseUrl = 'https://ТВОЙ_ID_ПРОЕКТА.supabase.co';
const String kSupabaseAnonKey = 'ТВОЙ_ANON_PUBLIC_КЛЮЧ';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarBrightness: Brightness.dark),
  );
  runApp(const PochtaReleaseApp());
}

class PochtaReleaseApp extends StatefulWidget {
  const PochtaReleaseApp({super.key});

  @override
  State<PochtaReleaseApp> createState() => _PochtaReleaseAppState();
}

class _PochtaReleaseAppState extends State<PochtaReleaseApp> {
  bool _isDarkTheme = true;
  String? _userName;
  String _userPhone = '+7 (999) 842-19-03';
  String _userAbout = 'На связи в Pochta';
  int _avatarIndex = 0;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('pochta_user_name');
      _userPhone = prefs.getString('pochta_user_phone') ?? '+7 (999) 842-19-03';
      _userAbout = prefs.getString('pochta_user_about') ?? 'На связи в Pochta';
      _avatarIndex = prefs.getInt('pochta_avatar_idx') ?? 0;
      _isDarkTheme = prefs.getBool('pochta_dark_theme') ?? true;
      _isReady = true;
    });
  }

  Future<void> _completeAuth(String name, String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pochta_user_name', name);
    await prefs.setString('pochta_user_phone', phone);
    setState(() {
      _userName = name;
      _userPhone = phone;
    });
  }

  Future<void> _toggleTheme(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pochta_dark_theme', val);
    setState(() => _isDarkTheme = val);
  }

  Future<void> _updateProfile({String? name, String? about, int? avatar}) async {
    final prefs = await SharedPreferences.getInstance();
    if (name != null && name.isNotEmpty) {
      await prefs.setString('pochta_user_name', name);
      _userName = name;
    }
    if (about != null && about.isNotEmpty) {
      await prefs.setString('pochta_user_about', about);
      _userAbout = about;
    }
    if (avatar != null) {
      await prefs.setInt('pochta_avatar_idx', avatar);
      _avatarIndex = avatar;
    }
    setState(() {});
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pochta_user_name');
    setState(() => _userName = null);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(backgroundColor: Color(0xFF090C12)),
      );
    }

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
      home: _userName == null
          ? PochtaWelcomeAuthScreen(onAuthorized: _completeAuth)
          : PochtaMainShell(
              isDarkTheme: _isDarkTheme,
              onToggleTheme: _toggleTheme,
              userName: _userName!,
              userPhone: _userPhone,
              userAbout: _userAbout,
              avatarIndex: _avatarIndex,
              onUpdateProfile: _updateProfile,
              onLogout: _logout,
            ),
    );
  }
}

// ============================================================================
// ОБЛАЧНЫЙ СЕРВИС SUPABASE (РЕАЛЬНАЯ СИНХРОНИЗАЦИЯ МЕЖДУ IPHONE)
// ============================================================================
class PochtaCloudApi {
  static bool get isLive =>
      kSupabaseUrl.startsWith('https://') && !kSupabaseUrl.contains('ТВОЙ_ID');

  static Map<String, String> get _headers => {
        'apikey': kSupabaseAnonKey,
        'Authorization': 'Bearer $kSupabaseAnonKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      };

  static Future<List>> loadRoomMessages(String roomId) async {
    if (!isLive) return [];
    try {
      final uri = Uri.parse(
        '$kSupabaseUrl/rest/v1/messages?room_id=eq.$roomId&order=id.asc&limit=120',
      );
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final List decoded = jsonDecode(response.body);
        return decoded.cast>();
      }
    } catch (_) {}
    return [];
  }

  static Future<bool> pushMessage({
    required String roomId,
    required String senderName,
    required String text,
    String msgType = 'text',
  }) async {
    if (!isLive) return false;
    try {
      final uri = Uri.parse('$kSupabaseUrl/rest/v1/messages');
      final response = await http.post(
        uri,
        headers: _headers,
        body: jsonEncode({
          'room_id': roomId,
          'sender_name': senderName,
          'text': text,
          'msg_type': msgType,
        }),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }
}

// ============================================================================
// ЭКРАН ПРИВЕТСТВИЯ И РЕГИСТРАЦИИ (РЕФЕРЕНС: ЛЕВЫЙ IPHONE)
// ============================================================================
class PochtaWelcomeAuthScreen extends StatefulWidget {
  final Function(String name, String phone) onAuthorized;
  const PochtaWelcomeAuthScreen({super.key, required this.onAuthorized});

  @override
  State<PochtaWelcomeAuthScreen> createState() =>
      _PochtaWelcomeAuthScreenState();
}

class _PochtaWelcomeAuthScreenState extends State<PochtaWelcomeAuthScreen> {
  bool _showInputs = false;
  final _nameController = TextEditingController(text: 'Ильяс');
  final _phoneController = TextEditingController(text: '+7 (999) 842-19-03');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090C12),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _WelcomeWavesPainter())),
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
                  const Spacer(flex: 3),
                  if (_showInputs) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141923).withOpacity(0.92),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: _nameController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Ваше имя',
                              labelStyle: TextStyle(color: Colors.white70),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Номер телефона',
                              labelStyle: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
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
                      onPressed: () {
                        if (!_showInputs) {
                          setState(() => _showInputs = true);
                        } else if (_nameController.text.trim().isNotEmpty) {
                          widget.onAuthorized(
                            _nameController.text.trim(),
                            _phoneController.text.trim(),
                          );
                        }
                      },
                      child: Text(
                        _showInputs ? 'Войти в Pochta' : 'Начать',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!_showInputs)
                    GestureDetector(
                      onTap: () => setState(() => _showInputs = true),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6, horizontal: 20),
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
    final topBlue = Paint()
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
          size.width * 0.45, size.height * 0.48, 0, size.height * 0.28)
      ..close();
    canvas.drawPath(topPath, topBlue);

    final wavePaint = Paint()
      ..shader = LinearGradient(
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
      ..cubicTo(size.width * 0.32, size.height * 0.54, size.width * 0.68,
          size.height * 0.72, size.width, size.height * 0.56)
      ..lineTo(size.width, size.height * 0.72)
      ..cubicTo(size.width * 0.65, size.height * 0.80, size.width * 0.30,
          size.height * 0.65, 0, size.height * 0.74)
      ..close();
    canvas.drawPath(wavePath, wavePaint);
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
// МОДЕЛИ ДАННЫХ ЧАТОВ И ЗВОНКОВ
// ============================================================================
enum MsgKind { text, stickerHeart, voice, photo }

class PochtaMessage {
  final String sender;
  final String text;
  final String time;
  final bool isMe;
  final MsgKind kind;
  final String? duration;

  PochtaMessage({
    required this.sender,
    required this.text,
    required this.time,
    required this.isMe,
    this.kind = MsgKind.text,
    this.duration,
  });
}

class PochtaRoom {
  final String roomId;
  final String title;
  final String phone;
  final String subtitle;
  final bool isOnline;
  final bool isGroup;
  bool isMuted;
  bool isPinned;
  int unread;
  final List<Color> colors;
  final String storyText;
  final List<PochtaMessage> demoMessages;

  PochtaRoom({
    required this.roomId,
    required this.title,
    required this.phone,
    required this.subtitle,
    required this.isOnline,
    this.isGroup = false,
    this.isMuted = false,
    this.isPinned = false,
    this.unread = 0,
    required this.colors,
    required this.storyText,
    required this.demoMessages,
  });
}

class CallHistoryItem {
  final String name;
  final String time;
  final bool isIncoming;
  final bool isMissed;
  final bool isVideo;
  final Color color;

  CallHistoryItem({
    required this.name,
    required this.time,
    required this.isIncoming,
    required this.isMissed,
    required this.isVideo,
    required this.color,
  });
}

// ============================================================================
// ГЛАВНЫЙ КОНТЕЙНЕР С ПЛАВАЮЩЕЙ ПАНЕЛЬЮ LIQUID GLASS
// ============================================================================
class PochtaMainShell extends StatefulWidget {
  final bool isDarkTheme;
  final ValueChanged<bool> onToggleTheme;
  final String userName;
  final String userPhone;
  final String userAbout;
  final int avatarIndex;
  final Function({String? name, String? about, int? avatar}) onUpdateProfile;
  final VoidCallback onLogout;

  const PochtaMainShell({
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
  State<PochtaMainShell> createState() => _PochtaMainShellState();
}

class _PochtaMainShellState extends State<PochtaMainShell> {
  int _tab = 0;
  late List<PochtaRoom> _rooms;
  late List<CallHistoryItem> _calls;

  @override
  void initState() {
    super.initState();
    _rooms = [
      PochtaRoom(
        roomId: 'pochta_global_live',
        title: 'Общий канал Pochta Live 🌐',
        phone: 'Облачный канал',
        subtitle: 'Синхронизация между iPhone',
        isOnline: true,
        isGroup: true,
        isPinned: true,
        unread: 1,
        colors: const [Color(0xFFFF9500), Color(0xFF2563EB)],
        storyText: 'Добро пожаловать в Pochta Live!',
        demoMessages: [
          PochtaMessage(
            sender: 'Pochta',
            text: 'Отправьте сообщение здесь — оно сохранится на сервере для второго iPhone!',
            time: 'Сейчас',
            isMe: false,
          ),
        ],
      ),
      PochtaRoom(
        roomId: 'alina_chat',
        title: 'Алина ❤️',
        phone: '+7 (916) 540-11-22',
        subtitle: 'Онлайн',
        isOnline: true,
        unread: 2,
        colors: const [Color(0xFFEC4899), Color(0xFFF97316)],
        storyText: 'Вечерняя прогулка по центру ✨',
        demoMessages: [
          PochtaMessage(
              sender: 'Алина ❤️',
              text: 'Я скучаю по тебе...',
              time: '21:40',
              isMe: false),
          PochtaMessage(
              sender: 'Я', text: 'Я тоже ❤️', time: '21:42', isMe: true),
          PochtaMessage(
              sender: 'Алина ❤️',
              text: 'Скоро увидимся?',
              time: '21:43',
              isMe: false),
          PochtaMessage(
              sender: 'Алина ❤️',
              text: 'Голосовое',
              time: '21:44',
              isMe: false,
              kind: MsgKind.voice,
              duration: '0:12'),
          PochtaMessage(
              sender: 'Я', text: 'Обязательно ❤️', time: '21:45', isMe: true),
          PochtaMessage(
              sender: 'Алина ❤️',
              text: 'Стикер',
              time: '21:46',
              isMe: false,
              kind: MsgKind.stickerHeart),
        ],
      ),
      PochtaRoom(
        roomId: 'ruslan_chat',
        title: 'Руслан',
        phone: '+7 (925) 310-88-44',
        subtitle: 'Онлайн',
        isOnline: true,
        unread: 1,
        colors: const [Color(0xFF2563EB), Color(0xFF06B6D4)],
        storyText: 'Тренировка закончена 💪',
        demoMessages: [
          PochtaMessage(
              sender: 'Руслан',
              text: 'Отлично, брат!',
              time: '20:32',
              isMe: false),
        ],
      ),
      PochtaRoom(
        roomId: 'madina_chat',
        title: 'Мадина',
        phone: '+7 (903) 712-45-90',
        subtitle: 'была сегодня в 19:20',
        isOnline: false,
        colors: const [Color(0xFFA855F7), Color(0xFFEC4899)],
        storyText: 'Новый кофе на районе ☕️',
        demoMessages: [
          PochtaMessage(
              sender: 'Мадина',
              text: 'Хорошо, спасибо!',
              time: '19:18',
              isMe: false),
        ],
      ),
      PochtaRoom(
        roomId: 'artur_chat',
        title: 'Артур',
        phone: '+7 (985) 201-67-12',
        subtitle: 'был сегодня в 18:05',
        isOnline: false,
        colors: const [Color(0xFF10B981), Color(0xFF3B82F6)],
        storyText: 'Ночной закат 🌇',
        demoMessages: [
          PochtaMessage(
              sender: 'Артур',
              text: 'Давай встретимся?',
              time: '17:50',
              isMe: false),
        ],
      ),
      PochtaRoom(
        roomId: 'family_chat',
        title: 'Семья',
        phone: 'Групповой чат • 5 участников',
        subtitle: 'Вы, Мама, Папа, Алина, Руслан',
        isOnline: true,
        isGroup: true,
        isMuted: true,
        colors: const [Color(0xFFF59E0B), Color(0xFFEF4444)],
        storyText: 'Семейные выходные',
        demoMessages: [
          PochtaMessage(
              sender: 'Семья',
              text: 'Фото',
              time: '15:27',
              isMe: false,
              kind: MsgKind.photo),
        ],
      ),
    ];

    _calls = [
      CallHistoryItem(
        name: 'Алина ❤️',
        time: 'Сегодня, 21:15',
        isIncoming: true,
        isMissed: false,
        isVideo: true,
        color: const Color(0xFFEC4899),
      ),
      CallHistoryItem(
        name: 'Руслан',
        time: 'Вчера, 19:40',
        isIncoming: false,
        isMissed: false,
        isVideo: false,
        color: const Color(0xFF2563EB),
      ),
      CallHistoryItem(
        name: 'Артур',
        time: '7 декабря, 16:12',
        isIncoming: true,
        isMissed: true,
        isVideo: false,
        color: const Color(0xFF10B981),
      ),
    ];
  }

  void _openRoom(PochtaRoom room) {
    setState(() => room.unread = 0);
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => PochtaChatScreen(
          room: room,
          myName: widget.userName,
          isDarkTheme: widget.isDarkTheme,
          onChanged: () => setState(() {}),
          onLogCall: (isVideo) {
            setState(() {
              _calls.insert(
                0,
                CallHistoryItem(
                  name: room.title,
                  time: 'Только что',
                  isIncoming: false,
                  isMissed: false,
                  isVideo: isVideo,
                  color: room.colors.first,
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

    final pages = [
      ChatsTabView(
        rooms: _rooms,
        isDarkTheme: isDark,
        userName: widget.userName,
        onOpenRoom: _openRoom,
        onTogglePin: (r) => setState(() => r.isPinned = !r.isPinned),
        onToggleMute: (r) => setState(() => r.isMuted = !r.isMuted),
        onDelete: (r) => setState(() => _rooms.remove(r)),
      ),
      ContactsTabView(
        rooms: _rooms,
        isDarkTheme: isDark,
        onOpenRoom: _openRoom,
        onAddContact: (name, phone) {
          final created = PochtaRoom(
            roomId: 'room_${DateTime.now().millisecondsSinceEpoch}',
            title: name,
            phone: phone,
            subtitle: 'Онлайн',
            isOnline: true,
            colors: const [Color(0xFFFF9500), Color(0xFFEF4444)],
            storyText: 'На связи в Pochta',
            demoMessages: [
              PochtaMessage(
                sender: widget.userName,
                text: 'Привет! Теперь мы на связи в Pochta 👋',
                time: 'Сейчас',
                isMe: true,
              ),
            ],
          );
          setState(() => _rooms.insert(0, created));
          _openRoom(created);
        },
      ),
      CallsTabView(calls: _calls, isDarkTheme: isDark),
      ProfileSettingsTabView(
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
      body: IndexedStack(index: _tab, children: pages),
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
                      ? const Color(0xFF141923).withOpacity(0.86)
                      : Colors.white.withOpacity(0.92),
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
                    _navItem(0, CupertinoIcons.chat_bubble_fill,
                        CupertinoIcons.chat_bubble, 'Чаты',
                        badge: _rooms.fold<int>(0, (s, r) => s + r.unread)),
                    _navItem(1, CupertinoIcons.person_2_fill,
                        CupertinoIcons.person_2, 'Контакты'),
                    _navItem(2, CupertinoIcons.phone_fill, CupertinoIcons.phone,
                        'Звонки'),
                    _navItem(3, CupertinoIcons.person_crop_circle_fill,
                        CupertinoIcons.person_crop_circle, 'Профиль'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData activeIcon, IconData idleIcon, String label,
      {int badge = 0}) {
    final active = _tab == index;
    const orange = Color(0xFFFF9500);
    final idleColor =
        widget.isDarkTheme ? const Color(0xFF8E95A2) : const Color(0xFF4B5563);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _tab = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: active
                ? (widget.isDarkTheme
                    ? Colors.white.withOpacity(0.1)
                    : orange.withOpacity(0.14))
                : Colors.transparent,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(active ? activeIcon : idleIcon,
                      color: active ? orange : idleColor, size: 22),
                  if (badge > 0)
                    Positioned(
                      right: -8,
                      top: -3,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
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
                  color: active ? orange : idleColor,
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
// ВКЛАДКА 1: ЧАТЫ + ФИЛЬТРЫ WHATSAPP + ИСТОРИИ
// ============================================================================
class ChatsTabView extends StatefulWidget {
  final List<PochtaRoom> rooms;
  final bool isDarkTheme;
  final String userName;
  final ValueChanged<PochtaRoom> onOpenRoom;
  final ValueChanged<PochtaRoom> onTogglePin;
  final ValueChanged<PochtaRoom> onToggleMute;
  final ValueChanged<PochtaRoom> onDelete;

  const ChatsTabView({
    super.key,
    required this.rooms,
    required this.isDarkTheme,
    required this.userName,
    required this.onOpenRoom,
    required this.onTogglePin,
    required this.onToggleMute,
    required this.onDelete,
  });

  @override
  State<ChatsTabView> createState() => _ChatsTabViewState();
}

class _ChatsTabViewState extends State<ChatsTabView> {
  String _search = '';
  int _filter = 0;

  void _openStory(String name, String text, List<Color> colors) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (_, __, ___) => Scaffold(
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
                          Text(name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      Text(text,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w700)),
                      const Text('Нажмите на экран, чтобы закрыть',
                          style: TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showActions(PochtaRoom room) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => CupertinoActionSheet(
        title: Text(room.title),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              widget.onTogglePin(room);
            },
            child: Text(room.isPinned ? 'Открепить' : 'Закрепить'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              widget.onToggleMute(room);
            },
            child: Text(room.isMuted ? 'Включить звук' : 'Без звука'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete(room);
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

    final sorted = [...widget.rooms]
      ..sort((a, b) => (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0));

    final filtered = sorted.where((r) {
      if (!r.title.toLowerCase().contains(_search.toLowerCase())) return false;
      if (_filter == 1) return !r.isGroup;
      if (_filter == 2) return r.isGroup;
      if (_filter == 3) return r.unread > 0;
      return true;
    }).toList();

    final filterTitles = ['Все', 'Личные', 'Группы', 'Непрочитанные'];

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
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: PochtaCloudApi.isLive
                            ? const Color(0xFF22C55E).withOpacity(0.16)
                            : const Color(0xFFFF9500).withOpacity(0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        PochtaCloudApi.isLive ? '● Live' : '● Локально',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: PochtaCloudApi.isLive
                              ? const Color(0xFF22C55E)
                              : const Color(0xFFFF9500),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        if (widget.rooms.isNotEmpty) {
                          widget.onOpenRoom(widget.rooms.first);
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
              ],
            ),
          ),

          // Поиск
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: searchBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                style: TextStyle(color: titleColor, fontSize: 15.5),
                decoration: InputDecoration(
                  hintText: 'Поиск',
                  hintStyle: TextStyle(color: subColor),
                  prefixIcon:
                      Icon(CupertinoIcons.search, color: subColor, size: 19),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 9),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Фильтры-капсулы
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filterTitles.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final sel = _filter == idx;
                return GestureDetector(
                  onTap: () => setState(() => _filter = idx),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: sel
                          ? const Color(0xFFFF9500)
                          : (isDark
                              ? const Color(0xFF1A1F2B)
                              : const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      filterTitles[idx],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                        color: sel
                            ? Colors.black
                            : (isDark
                                ? const Color(0xFFD1D5DB)
                                : const Color(0xFF374151)),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Истории
          SizedBox(
            height: 84,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _storyCircle(
                  title: 'Истории',
                  letter: widget.userName.characters.first,
                  isOwn: true,
                  colors: const [Color(0xFF374151), Color(0xFF1F2937)],
                  textColor: titleColor,
                  onTap: () => _openStory(
                    widget.userName,
                    'Моя история в Pochta ✨',
                    const [Color(0xFF1D4ED8), Color(0xFFFF9500)],
                  ),
                ),
                ...widget.rooms.skip(1).take(4).map(
                      (r) => _storyCircle(
                        title: r.title.split(' ').first,
                        letter: r.title.characters.first,
                        isOwn: false,
                        colors: r.colors,
                        textColor: titleColor,
                        onTap: () => _openStory(r.title, r.storyText, r.colors),
                      ),
                    ),
              ],
            ),
          ),

          Divider(
              height: 1, color: isDark ? Colors.white10 : Colors.black12),

          // Список чатов
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 100),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 78,
                color: isDark ? Colors.white10 : Colors.black12,
              ),
              itemBuilder: (context, idx) {
                final room = filtered[idx];
                final last = room.demoMessages.last;
                final preview = last.kind == MsgKind.stickerHeart
                    ? '💌 Стикер Pochta'
                    : (last.kind == MsgKind.photo
                        ? 'Фото'
                        : (last.kind == MsgKind.voice
                            ? '🎤 Голосовое (${last.duration})'
                            : last.text));

                return InkWell(
                  onTap: () => widget.onOpenRoom(room),
                  onLongPress: () => _showActions(room),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 11),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: room.colors),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            room.title.characters.first,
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      room.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w600,
                                        color: titleColor,
                                      ),
                                    ),
                                  ),
                                  Text(last.time,
                                      style: TextStyle(
                                          fontSize: 12.5, color: subColor)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  if (last.isMe) ...[
                                    const Icon(Icons.done_all,
                                        size: 16, color: Color(0xFF3B82F6)),
                                    const SizedBox(width: 4),
                                  ],
                                  Expanded(
                                    child: Text(
                                      preview,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 14.5, color: subColor),
                                    ),
                                  ),
                                  if (room.isMuted)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 6),
                                      child: Icon(CupertinoIcons.bell_slash,
                                          size: 16, color: subColor),
                                    ),
                                  if (room.unread > 0)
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
                                        '${room.unread}',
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

  Widget _storyCircle({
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
                            colors: [Color(0xFFFF9500), Color(0xFFEC4899)]),
                    border: isOwn
                        ? Border.all(
                            color: Colors.grey.withOpacity(0.45), width: 1.5)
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
                    child: Text(letter,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700)),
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
                        border: Border.all(
                            color: const Color(0xFF0A0D14), width: 1.5),
                      ),
                      child:
                          const Icon(Icons.add, color: Colors.white, size: 13),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(title, style: TextStyle(fontSize: 11.5, color: textColor)),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// ЭКРАН ПЕРЕПИСКИ (LIVE SUPABASE + ЛОКАЛЬНЫЙ FALLBACK)
// ============================================================================
class PochtaChatScreen extends StatefulWidget {
  final PochtaRoom room;
  final String myName;
  final bool isDarkTheme;
  final VoidCallback onChanged;
  final ValueChanged<bool> onLogCall;

  const PochtaChatScreen({
    super.key,
    required this.room,
    required this.myName,
    required this.isDarkTheme,
    required this.onChanged,
    required this.onLogCall,
  });

  @override
  State<PochtaChatScreen> createState() => _PochtaChatScreenState();
}

class _PochtaChatScreenState extends State<PochtaChatScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _syncTimer;
  String? _playingId;
  bool _typing = false;

  @override
  void initState() {
    super.initState();
    if (PochtaCloudApi.isLive) {
      _pullRemoteMessages();
      _syncTimer =
          Timer.periodic(const Duration(seconds: 2), (_) => _pullRemoteMessages());
    }
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  String _nowTime() {
    final t = TimeOfDay.now();
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _pullRemoteMessages() async {
    final rows = await PochtaCloudApi.loadRoomMessages(widget.room.roomId);
    if (!mounted || rows.isEmpty) return;

    setState(() {
      widget.room.demoMessages
        ..clear()
        ..addAll(rows.map((r) {
          final sender = (r['sender_name'] ?? 'Гость').toString();
          final type = (r['msg_type'] ?? 'text').toString();
          return PochtaMessage(
            sender: sender,
            text: (r['text'] ?? '').toString(),
            time: _nowTime(),
            isMe: sender == widget.myName,
            kind: type == 'sticker'
                ? MsgKind.stickerHeart
                : (type == 'voice' ? MsgKind.voice : MsgKind.text),
            duration: type == 'voice' ? '0:08' : null,
          );
        }));
    });
    widget.onChanged();
  }

  Future<void> _send({
    MsgKind kind = MsgKind.text,
    String? overrideText,
    String? duration,
  }) async {
    final txt = overrideText ?? _inputCtrl.text.trim();
    if (kind == MsgKind.text && txt.isEmpty) return;
    if (kind == MsgKind.text) _inputCtrl.clear();

    HapticFeedback.lightImpact();
    setState(() {
      widget.room.demoMessages.add(
        PochtaMessage(
          sender: widget.myName,
          text: txt,
          time: _nowTime(),
          isMe: true,
          kind: kind,
          duration: duration,
        ),
      );
    });
    widget.onChanged();
    _scrollBottom();

    if (PochtaCloudApi.isLive) {
      await PochtaCloudApi.pushMessage(
        roomId: widget.room.roomId,
        senderName: widget.myName,
        text: txt,
        msgType: kind == MsgKind.stickerHeart
            ? 'sticker'
            : (kind == MsgKind.voice ? 'voice' : 'text'),
      );
      _pullRemoteMessages();
    } else {
      // Демо-автоответ, если ключи Supabase ещё не вставлены
      setState(() => _typing = true);
      Future.delayed(const Duration(milliseconds: 1300), () {
        if (!mounted) return;
        setState(() {
          _typing = false;
          widget.room.demoMessages.add(
            PochtaMessage(
              sender: widget.room.title,
              text: 'Принято! Сообщение доставлено в Pochta ✨',
              time: _nowTime(),
              isMe: false,
            ),
          );
        });
        widget.onChanged();
        _scrollBottom();
      });
    }
  }

  void _scrollBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final barBg = isDark ? const Color(0xFF11151E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subColor = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);
    final inBubble = isDark ? const Color(0xFF222630) : Colors.white;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0E121A) : const Color(0xFFEAECEF),
      appBar: AppBar(
        backgroundColor: barBg,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(CupertinoIcons.back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: widget.room.colors.first,
              child: Text(widget.room.title.characters.first,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.room.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textColor)),
                  Text(
                    _typing ? 'печатает...' : widget.room.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: _typing
                          ? const Color(0xFFFF9500)
                          : const Color(0xFF22C55E),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(CupertinoIcons.phone,
                color: Color(0xFFFF9500), size: 22),
            onPressed: () {
              widget.onLogCall(false);
              _openCallDialog(false);
            },
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.video_camera,
                color: Color(0xFFFF9500), size: 27),
            onPressed: () {
              widget.onLogCall(true);
              _openCallDialog(true);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
              child: CustomPaint(painter: _WallpaperPainter(isDark: isDark))),
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  itemCount: widget.room.demoMessages.length,
                  itemBuilder: (context, idx) {
                    final m = widget.room.demoMessages[idx];
                    if (m.kind == MsgKind.stickerHeart) {
                      return Align(
                        alignment:
                            m.isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: const Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          child: HeartEnvelopeSticker(),
                        ),
                      );
                    }

                    return Align(
                      alignment:
                          m.isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: m.kind == MsgKind.photo
                            ? const EdgeInsets.all(6)
                            : const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 9),
                        constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.78),
                        decoration: BoxDecoration(
                          color: m.isMe ? const Color(0xFFFF9500) : inBubble,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(18),
                            topRight: const Radius.circular(18),
                            bottomLeft: Radius.circular(m.isMe ? 18 : 4),
                            bottomRight: Radius.circular(m.isMe ? 4 : 18),
                          ),
                        ),
                        child: m.kind == MsgKind.photo
                            ? _photoCard(m.time)
                            : (m.kind == MsgKind.voice
                                ? _voiceRow(idx, m, textColor, subColor)
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (!m.isMe && widget.room.isGroup)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 3),
                                          child: Text(
                                            m.sender,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFFFF9500),
                                            ),
                                          ),
                                        ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              m.text,
                                              style: TextStyle(
                                                fontSize: 15.5,
                                                color: m.isMe
                                                    ? Colors.white
                                                    : textColor,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 7),
                                          Text(
                                            m.time,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: m.isMe
                                                  ? Colors.white.withOpacity(0.85)
                                                  : subColor,
                                            ),
                                          ),
                                          if (m.isMe) ...[
                                            const SizedBox(width: 3),
                                            const Icon(Icons.done_all,
                                                size: 15, color: Colors.white),
                                          ],
                                        ],
                                      ),
                                    ],
                                  )),
                      ),
                    );
                  },
                ),
              ),
              Container(
                color: barBg,
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(CupertinoIcons.paperclip,
                            color: subColor, size: 22),
                        onPressed: () =>
                            _send(kind: MsgKind.photo, overrideText: 'Фото'),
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
                                  controller: _inputCtrl,
                                  style:
                                      TextStyle(color: textColor, fontSize: 15),
                                  decoration: InputDecoration(
                                    hintText: 'Сообщение...',
                                    hintStyle: TextStyle(color: subColor),
                                    border: InputBorder.none,
                                  ),
                                  onSubmitted: (_) => _send(),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _send(
                                    kind: MsgKind.stickerHeart,
                                    overrideText: '💌'),
                                child: Icon(CupertinoIcons.smiley,
                                    color: subColor, size: 22),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _send(),
                        onLongPress: () => _send(
                            kind: MsgKind.voice,
                            overrideText: '🎤 Голосовое',
                            duration: '0:07'),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF9500),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(CupertinoIcons.paperplane_fill,
                              color: Colors.white, size: 19),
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

  Widget _voiceRow(
      int index, PochtaMessage m, Color textColor, Color subColor) {
    final playing = _playingId == '$index';
    final bars = [8.0, 14.0, 20.0, 11.0, 18.0, 22.0, 9.0, 16.0, 19.0, 12.0, 15.0, 8.0];
    return GestureDetector(
      onTap: () => setState(() => _playingId = playing ? null : '$index'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: m.isMe ? Colors.white : const Color(0xFFFF9500),
              shape: BoxShape.circle,
            ),
            child: Icon(
              playing ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
              size: 15,
              color: m.isMe ? const Color(0xFFFF9500) : Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Row(
            children: List.generate(bars.length, (i) {
              return Container(
                width: 2.6,
                height: bars[i],
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: m.isMe
                      ? Colors.white
                      : (playing && i < 6
                          ? const Color(0xFFFF9500)
                          : textColor.withOpacity(0.65)),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
          const SizedBox(width: 10),
          Text(m.duration ?? '0:12',
              style: TextStyle(
                  fontSize: 12, color: m.isMe ? Colors.white : subColor)),
        ],
      ),
    );
  }

  Widget _photoCard(String time) {
    return Container(
      width: 210,
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
            colors: [Color(0xFF1E3A8A), Color(0xFFFF9500)]),
      ),
      alignment: Alignment.bottomRight,
      padding: const EdgeInsets.all(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
            color: Colors.black54, borderRadius: BorderRadius.circular(6)),
        child: Text(time,
            style: const TextStyle(color: Colors.white, fontSize: 11)),
      ),
    );
  }

  void _openCallDialog(bool video) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(video ? 'Видеозвонок Pochta' : 'Аудиозвонок Pochta'),
        content: Text('Вызов ${widget.room.title}...'),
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
              child: Icon(CupertinoIcons.heart, color: Colors.white70, size: 16)),
          const Positioned(
              right: 8,
              top: 12,
              child: Icon(CupertinoIcons.heart_fill,
                  color: Color(0xFFEF4444), size: 18)),
          Transform.rotate(
            angle: -0.14,
            child: Container(
              width: 104,
              height: 74,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF111827), width: 2.5),
              ),
              child: const Center(
                child: Icon(CupertinoIcons.heart_fill,
                    color: Color(0xFFEF4444), size: 32),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WallpaperPainter extends CustomPainter {
  final bool isDark;
  _WallpaperPainter({required this.isDark});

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
              const Rect.fromLTWH(0, 0, 26, 18), const Radius.circular(3)),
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
class ContactsTabView extends StatelessWidget {
  final List<PochtaRoom> rooms;
  final bool isDarkTheme;
  final ValueChanged<PochtaRoom> onOpenRoom;
  final Function(String name, String phone) onAddContact;

  const ContactsTabView({
    super.key,
    required this.rooms,
    required this.isDarkTheme,
    required this.onOpenRoom,
    required this.onAddContact,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Контакты',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: textColor)),
                IconButton(
                  icon: const Icon(CupertinoIcons.person_add_solid,
                      color: Color(0xFFFF9500)),
                  onPressed: () {
                    final n = TextEditingController();
                    final p = TextEditingController(text: '+7 (999) ');
                    showCupertinoDialog(
                      context: context,
                      builder: (_) => CupertinoAlertDialog(
                        title: const Text('Новый контакт'),
                        content: Column(
                          children: [
                            const SizedBox(height: 10),
                            CupertinoTextField(controller: n, placeholder: 'Имя'),
                            const SizedBox(height: 8),
                            CupertinoTextField(controller: p, placeholder: 'Телефон'),
                          ],
                        ),
                        actions: [
                          CupertinoDialogAction(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Отмена')),
                          CupertinoDialogAction(
                            isDefaultAction: true,
                            onPressed: () {
                              if (n.text.trim().isNotEmpty) {
                                Navigator.pop(context);
                                onAddContact(n.text.trim(), p.text.trim());
                              }
                            },
                            child: const Text('Создать'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: rooms.length,
              itemBuilder: (context, idx) {
                final c = rooms[idx];
                return ListTile(
                  onTap: () => onOpenRoom(c),
                  leading: CircleAvatar(
                    backgroundColor: c.colors.first,
                    child: Text(c.title.characters.first,
                        style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text(c.title,
                      style: TextStyle(
                          color: textColor, fontWeight: FontWeight.w600)),
                  subtitle: Text(c.phone, style: TextStyle(color: subColor)),
                  trailing: const Icon(CupertinoIcons.chat_bubble_fill,
                      color: Color(0xFFFF9500), size: 20),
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
class CallsTabView extends StatelessWidget {
  final List<CallHistoryItem> calls;
  final bool isDarkTheme;

  const CallsTabView({super.key, required this.calls, required this.isDarkTheme});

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
            child: Text('Звонки',
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: textColor)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: calls.length,
              itemBuilder: (context, idx) {
                final item = calls[idx];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: item.color,
                    child: Text(item.name.characters.first,
                        style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text(
                    item.name,
                    style: TextStyle(
                      color: item.isMissed ? const Color(0xFFEF4444) : textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(item.time, style: TextStyle(color: subColor)),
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
class ProfileSettingsTabView extends StatefulWidget {
  final bool isDarkTheme;
  final ValueChanged<bool> onToggleTheme;
  final String userName;
  final String userPhone;
  final String userAbout;
  final int avatarIndex;
  final Function({String? name, String? about, int? avatar}) onUpdateProfile;
  final VoidCallback onLogout;

  const ProfileSettingsTabView({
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
  State<ProfileSettingsTabView> createState() => _ProfileSettingsTabViewState();
}

class _ProfileSettingsTabViewState extends State<ProfileSettingsTabView> {
  bool _readReceipts = true;
  bool _notifications = true;
  double _cacheMb = 64.5;

  final List<Color> _avatarColors = const [
    Color(0xFF2563EB),
    Color(0xFFFF9500),
    Color(0xFF10B981),
  ];

  void _openEdit() {
    final n = TextEditingController(text: widget.userName);
    final a = TextEditingController(text: widget.userAbout);
    final isDark = widget.isDarkTheme;
    final txt = isDark ? Colors.white : const Color(0xFF111827);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF151A24) : Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Редактировать профиль',
                style: TextStyle(
                    fontSize: 19, fontWeight: FontWeight.bold, color: txt)),
            const SizedBox(height: 14),
            TextField(
                controller: n,
                style: TextStyle(color: txt),
                decoration: const InputDecoration(labelText: 'Имя')),
            const SizedBox(height: 10),
            TextField(
                controller: a,
                style: TextStyle(color: txt),
                decoration: const InputDecoration(labelText: 'О себе')),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9500)),
                onPressed: () {
                  widget.onUpdateProfile(
                      name: n.text.trim(), about: a.text.trim());
                  Navigator.pop(ctx);
                },
                child: const Text('Сохранить',
                    style: TextStyle(
                        color: Colors.black, fontWeight: FontWeight.w600)),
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
          Text('Профиль',
              style: TextStyle(
                  fontSize: 32, fontWeight: FontWeight.w700, color: textColor)),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _openEdit,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: cardColor, borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => widget.onUpdateProfile(
                        avatar: (widget.avatarIndex + 1) % _avatarColors.length),
                    child: CircleAvatar(
                      radius: 32,
                      backgroundColor: _avatarColors[widget.avatarIndex],
                      child: Text(widget.userName.characters.first,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.userName,
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: textColor)),
                        const Text('Онлайн',
                            style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF22C55E),
                                fontWeight: FontWeight.w600)),
                        Text('${widget.userPhone} • ${widget.userAbout}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12.5, color: subColor)),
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
                color: cardColor, borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                const Icon(CupertinoIcons.moon_fill, color: Color(0xFFFF9500)),
                const SizedBox(width: 12),
                Expanded(
                    child: Text('Тёмная тема',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: textColor))),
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
                color: cardColor, borderRadius: BorderRadius.circular(20)),
            child: Column(
              children: [
                _tile(CupertinoIcons.hand_raised, const Color(0xFF06B6D4),
                    'Конфиденциальность',
                    trailing: _readReceipts ? 'Отчёты вкл.' : 'Выкл.',
                    textColor: textColor,
                    subColor: subColor,
                    onTap: () => setState(() => _readReceipts = !_readReceipts)),
                _tile(CupertinoIcons.bell, const Color(0xFFEF4444),
                    'Уведомления',
                    trailing: _notifications ? 'Вкл.' : 'Выкл.',
                    textColor: textColor,
                    subColor: subColor,
                    onTap: () =>
                        setState(() => _notifications = !_notifications)),
                _tile(CupertinoIcons.circle_grid_3x3, const Color(0xFF10B981),
                    'Данные и память',
                    trailing: '${_cacheMb.toStringAsFixed(1)} МБ',
                    textColor: textColor,
                    subColor: subColor,
                    isLast: true,
                    onTap: () => setState(() => _cacheMb = 0.0)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: widget.onLogout,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                  color: cardColor, borderRadius: BorderRadius.circular(18)),
              alignment: Alignment.center,
              child: const Text('Сменить аккаунт / Выйти',
                  style: TextStyle(
                      color: Color(0xFFEF4444),
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, Color color, String title,
      {String? trailing,
      required Color textColor,
      required Color subColor,
      bool isLast = false,
      required VoidCallback onTap}) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
                color: color.withOpacity(0.18),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 17),
          ),
          title: Text(title, style: TextStyle(color: textColor, fontSize: 15.5)),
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
}
