
import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PochtaApp());
}

// =====================================================
// POCHTA BRAND
// =====================================================

const Color bg = Color(0xFF080B14);
const Color surface = Color(0xFF111827);
const Color surface2 = Color(0xFF20293A);
const Color orange = Color(0xFFFF961A);
const Color muted = Color(0xFF929CAF);
const Color blue = Color(0xFF3478F6);
const Color green = Color(0xFF35C879);

class PochtaApp extends StatelessWidget {
  const PochtaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POCHTA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: orange,
          surface: surface,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        splashColor: orange.withOpacity(.12),
        highlightColor: orange.withOpacity(.05),
      ),
      home: const SplashScreen(),
    );
  }
}

// =====================================================
// ANIMATED SPLASH
// =====================================================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> scale;
  late Animation<double> opacity;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    scale = CurvedAnimation(
      parent: controller,
      curve: Curves.elasticOut,
    );

    opacity = CurvedAnimation(
      parent: controller,
      curve: Curves.easeIn,
    );

    controller.forward();

    Timer(const Duration(milliseconds: 2600), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 900),
          pageBuilder: (_, animation, __) =>
              const WelcomeScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const BrandBackground(),
          Center(
            child: AnimatedBuilder(
              animation: controller,
              builder: (_, child) {
                return FadeTransition(
                  opacity: opacity,
                  child: ScaleTransition(
                    scale: scale,
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PochtaLogo(size: 130),
                  const SizedBox(height: 25),
                  const Text(
                    'Pochta',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Твои люди. Твои сообщения. Твой мир.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 35),
                  const SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      color: orange,
                      strokeWidth: 2,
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

// =====================================================
// BACKGROUND
// =====================================================

class BrandBackground extends StatelessWidget {
  const BrandBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -180,
          left: -140,
          child: glow(350, blue.withOpacity(.20)),
        ),
        Positioned(
          bottom: -180,
          right: -130,
          child: glow(380, orange.withOpacity(.16)),
        ),
        Positioned(
          top: 0,
          right: -180,
          child: Transform.rotate(
            angle: -.5,
            child: Container(
              width: 250,
              height: 650,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    orange.withOpacity(.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget glow(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 110,
            spreadRadius: 35,
          ),
        ],
      ),
    );
  }
}

// =====================================================
// LOGO
// =====================================================

class PochtaLogo extends StatelessWidget {
  const PochtaLogo({super.key, this.size = 70});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF161D2E),
        borderRadius: BorderRadius.circular(size * .24),
        border: Border.all(
          color: Colors.white.withOpacity(.09),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.5),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: orange.withOpacity(.12),
            blurRadius: 30,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.mark_email_read_rounded,
            size: size * .70,
            color: const Color(0xFFE8EAF5),
          ),
          Positioned(
            top: size * .15,
            child: Icon(
              Icons.mail_rounded,
              size: size * .69,
              color: orange,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// WELCOME SCREEN
// =====================================================

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void openAuth(BuildContext context, bool register) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, animation, __) =>
            PhoneScreen(register: register),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, .15),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const BrandBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  const PochtaLogo(size: 125),
                  const SizedBox(height: 25),
                  const Text(
                    'Pochta',
                    style: TextStyle(
                      fontSize: 53,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Твои люди. Твои сообщения.\nТвой мир.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: muted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 23),
                  Container(
                    height: 3,
                    width: 150,
                    decoration: BoxDecoration(
                      color: orange,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const Spacer(flex: 3),
                  PrimaryButton(
                    title: 'Начать',
                    onPressed: () => openAuth(context, true),
                  ),
                  const SizedBox(height: 13),
                  TextButton(
                    onPressed: () => openAuth(context, false),
                    child: const Text(
                      'У меня уже есть аккаунт · Войти',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Продолжая, вы соглашаетесь с условиями использования',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: muted,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// PRIMARY BUTTON
// =====================================================

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.title,
    required this.onPressed,
  });

  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 57,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: orange,
          foregroundColor: Colors.black,
          elevation: 8,
          shadowColor: orange.withOpacity(.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

// =====================================================
// PHONE AUTHENTICATION
// =====================================================

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key, required this.register});

  final bool register;

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final phoneController = TextEditingController();
  String countryCode = '+91';
  bool loading = false;
  String? error;

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  void continuePhone() async {
    final phone = phoneController.text.trim();

    if (phone.length < 7) {
      setState(() => error = 'Введите корректный номер телефона');
      return;
    }

    setState(() {
      error = null;
      loading = true;
    });

    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OtpScreen(
          phone: '$countryCode $phone',
        ),
      ),
    );

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const BrandBackground(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(25),
              children: [
                IconButton(
                  alignment: Alignment.centerLeft,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                const SizedBox(height: 35),
                const PochtaLogo(size: 72),
                const SizedBox(height: 30),
                Text(
                  widget.register ? 'Создать аккаунт' : 'С возвращением!',
                  style: const TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Введите номер телефона. Мы отправим вам код подтверждения.',
                  style: TextStyle(
                    color: muted,
                    height: 1.5,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 38),
                const Text(
                  'Номер телефона',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: surface2,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: countryCode,
                          dropdownColor: surface,
                          items: const [
                            DropdownMenuItem(
                              value: '+91',
                              child: Text('🇮🇳 +91'),
                            ),
                            DropdownMenuItem(
                              value: '+7',
                              child: Text('🇷🇺 +7'),
                            ),
                            DropdownMenuItem(
                              value: '+1',
                              child: Text('🇺🇸 +1'),
                            ),
                            DropdownMenuItem(
                              value: '+44',
                              child: Text('🇬🇧 +44'),
                            ),
                            DropdownMenuItem(
                              value: '+971',
                              child: Text('🇦🇪 +971'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => countryCode = value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          hintText: 'Номер телефона',
                          filled: true,
                          fillColor: surface2,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    error!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ],
                const SizedBox(height: 25),
                PrimaryButton(
                  title: loading ? 'Подождите...' : 'Продолжить',
                  onPressed: loading ? () {} : continuePhone,
                ),
                const SizedBox(height: 18),
                const Text(
                  'Мы используем ваш номер для защиты аккаунта и подтверждения личности.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// SMS OTP SCREEN
// =====================================================

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phone});

  final String phone;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final codeController = TextEditingController();
  bool loading = false;
  String? error;
  int seconds = 30;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (seconds > 0) {
        setState(() => seconds--);
      } else {
        t.cancel();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    codeController.dispose();
    super.dispose();
  }

  Future<void> verify() async {
    setState(() {
      loading = true;
      error = null;
    });

    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    // DEMO ONLY.
    // Real verification must use Firebase Phone Auth.
    if (codeController.text.trim() == '123456') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const ProfileSetupScreen(),
        ),
        (_) => false,
      );
    } else {
      setState(() {
        error = 'Неверный код. Попробуйте ещё раз.';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const BrandBackground(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(25),
              children: [
                IconButton(
                  alignment: Alignment.centerLeft,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                const SizedBox(height: 35),
                const Icon(
                  Icons.mark_email_read_rounded,
                  size: 75,
                  color: orange,
                ),
                const SizedBox(height: 30),
                const Text(
                  'Подтверждение номера',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Введите шестизначный код, отправленный на ${widget.phone}',
                  style: const TextStyle(
                    color: muted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 35),
                TextField(
                  controller: codeController,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    letterSpacing: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hintText: '••••••',
                    counterText: '',
                    filled: true,
                    fillColor: surface2,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ],
                const SizedBox(height: 25),
                PrimaryButton(
                  title: loading ? 'Проверка...' : 'Подтвердить',
                  onPressed: loading ? () {} : verify,
                ),
                const SizedBox(height: 22),
                Center(
                  child: TextButton(
                    onPressed: seconds == 0
                        ? () {
                            setState(() => seconds = 30);
                          }
                        : null,
                    child: Text(
                      seconds == 0
                          ? 'Отправить код повторно'
                          : 'Повторная отправка через $seconds сек.',
                      style: const TextStyle(color: orange),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'ДЕМО: код для проверки интерфейса — 123456.\nНастоящее SMS пока не отправляется.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// PROFILE SETUP
// =====================================================

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final nameController = TextEditingController();
  final aboutController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    aboutController.dispose();
    super.dispose();
  }

  void finish() {
    if (nameController.text.trim().isEmpty) return;

    currentName = nameController.text.trim();
    currentAbout = aboutController.text.trim();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const BrandBackground(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(25),
              children: [
                const SizedBox(height: 35),
                const Text(
                  'Добро пожаловать в POCHTA!',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Давайте создадим ваш профиль.',
                  style: TextStyle(color: muted),
                ),
                const SizedBox(height: 35),
                const Center(
                  child: CircleAvatar(
                    radius: 55,
                    backgroundColor: surface2,
                    child: Icon(
                      Icons.add_a_photo_outlined,
                      color: orange,
                      size: 35,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const Text('Ваше имя'),
                const SizedBox(height: 10),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    hintText: 'Как вас зовут?',
                    filled: true,
                    fillColor: surface2,
                  ),
                ),
                const SizedBox(height: 20),
                const Text('О себе'),
                const SizedBox(height: 10),
                TextField(
                  controller: aboutController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Расскажите немного о себе',
                    filled: true,
                    fillColor: surface2,
                  ),
                ),
                const SizedBox(height: 30),
                PrimaryButton(
                  title: 'Завершить регистрацию',
                  onPressed: finish,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String currentName = 'Мой профиль';
String currentAbout = 'В POCHTA';

// =====================================================
// CHAT MODEL
// =====================================================

class ChatMessage {
  ChatMessage({
    required this.text,
    required this.time,
    required this.mine,
  });

  String text;
  String time;
  bool mine;
}

class Chat {
  Chat({
    required this.name,
    required this.avatar,
    required this.last,
    required this.time,
    this.online = false,
    this.unread = 0,
    List<ChatMessage>? messages,
  }) : messages = messages ?? [];

  String name;
  String avatar;
  String last;
  String time;
  bool online;
  int unread;
  List<ChatMessage> messages;
}

final List<Chat> chats = [
  Chat(
    name: 'Алина ❤️',
    avatar: 'А',
    last: 'Я скучаю по тебе...',
    time: '21:45',
    online: true,
    unread: 2,
    messages: [
      ChatMessage(
        text: 'Я скучаю по тебе...',
        time: '21:40',
        mine: false,
      ),
      ChatMessage(
        text: 'Я тоже ❤️',
        time: '21:42',
        mine: true,
      ),
      ChatMessage(
        text: 'Скоро увидимся?',
        time: '21:43',
        mine: false,
      ),
      ChatMessage(
        text: 'Обязательно ❤️',
        time: '21:45',
        mine: true,
      ),
    ],
  ),
  Chat(
    name: 'Руслан',
    avatar: 'Р',
    last: 'Отлично, брат!',
    time: '20:32',
    unread: 1,
  ),
  Chat(
    name: 'Мадина',
    avatar: 'М',
    last: 'Хорошо, спасибо!',
    time: '19:18',
  ),
  Chat(
    name: 'Артур',
    avatar: 'А',
    last: 'Давай встретимся?',
    time: '17:50',
  ),
  Chat(
    name: 'Семья',
    avatar: 'С',
    last: 'Фото',
    time: '15:27',
  ),
];

// =====================================================
// MAIN APPLICATION
// =====================================================

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  String search = '';

  final titles = [
    'Чаты',
    'Контакты',
    'Звонки',
    'Профиль',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            titles[tab],
            key: ValueKey(tab),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _search,
          ),
          IconButton(
            icon: const Icon(Icons.edit_square, color: orange),
            onPressed: _newChat,
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, .04),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: IndexedStack(
          key: ValueKey(tab),
          index: tab,
          children: [
            ChatsPage(onRefresh: () => setState(() {})),
            ContactsPage(onRefresh: () => setState(() {})),
            const CallsPage(),
            const ProfilePage(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(13, 5, 13, 9),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: const Color(0xFF171E2D),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: Colors.white.withOpacity(.07),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.35),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _nav(Icons.chat_bubble, 'Чаты', 0),
              _nav(Icons.people_outline, 'Контакты', 1),
              _nav(Icons.call_outlined, 'Звонки', 2),
              _nav(Icons.person_outline, 'Профиль', 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _nav(IconData icon, String title, int index) {
    final active = tab == index;

    return GestureDetector(
      onTap: () => setState(() => tab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: active ? orange.withOpacity(.09) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: active ? 1.12 : 1,
              duration: const Duration(milliseconds: 220),
              child: Icon(
                icon,
                color: active ? orange : muted,
                size: 23,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: active ? orange : muted,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _search() async {
    final result = await showSearch<Chat?>(
      context: context,
      delegate: PochtaSearch(),
    );

    if (result != null && mounted) {
      openChat(result);
    }
  }

  void openChat(Chat chat) {
    chat.unread = 0;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConversationPage(chat: chat),
      ),
    ).then((_) => setState(() {}));
  }

  void _newChat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NewChatPage(),
      ),
    ).then((_) => setState(() {}));
  }
}

// =====================================================
// CHATS PAGE
// =====================================================

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key, required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = chats.where((chat) {
      return chat.name.toLowerCase().contains(query.toLowerCase());
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 25),
      children: [
        TextField(
          onChanged: (value) => setState(() => query = value),
          decoration: InputDecoration(
            hintText: 'Поиск',
            prefixIcon: const Icon(Icons.search, color: muted),
            filled: true,
            fillColor: surface2,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Истории',
          style: TextStyle(
            color: muted,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 105,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              StoryAvatar(
                name: 'Моя история',
                letter: '+',
                onTap: () => showNotice(context, 'Добавление истории'),
              ),
              ...chats.map(
                (chat) => StoryAvatar(
                  name: chat.name,
                  letter: chat.avatar,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StoryPage(name: chat.name),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(color: Color(0xFF252D3D)),
        ...filtered.map(
          (chat) => ChatTile(
            chat: chat,
            onTap: () {
              chat.unread = 0;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ConversationPage(chat: chat),
                ),
              ).then((_) {
                if (mounted) {
                  setState(() {});
                  widget.onRefresh();
                }
              });
            },
            onDelete: () {
              setState(() => chats.remove(chat));
              widget.onRefresh();
            },
          ),
        ),
      ],
    );
  }
}

// =====================================================
// STORIES
// =====================================================

class StoryAvatar extends StatelessWidget {
  const StoryAvatar({
    super.key,
    required this.name,
    required this.letter,
    required this.onTap,
  });

  final String name;
  final String letter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 75,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const SweepGradient(
                  colors: [orange, blue, Colors.purple, orange],
                ),
              ),
              child: CircleAvatar(
                radius: 27,
                backgroundColor: surface2,
                child: Text(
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
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// CHAT TILE
// =====================================================

class ChatTile extends StatelessWidget {
  const ChatTile({
    super.key,
    required this.chat,
    required this.onTap,
    required this.onDelete,
  });

  final Chat chat;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ObjectKey(chat),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 25),
        color: Colors.red.withOpacity(.7),
        child: const Icon(Icons.delete),
      ),
      onDismissed: (_) => onDelete(),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: avatarColor(chat.avatar),
                child: Text(
                  chat.avatar,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chat.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      chat.last,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    chat.time,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 7),
                  if (chat.unread > 0)
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: blue,
                      child: Text(
                        '${chat.unread}',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// CONVERSATION PAGE
// =====================================================

class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key, required this.chat});

  final Chat chat;

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  void send() {
    final value = controller.text.trim();

    if (value.isEmpty) return;

    setState(() {
      widget.chat.messages.add(
        ChatMessage(
          text: value,
          time: TimeOfDay.now().format(context),
          mine: true,
        ),
      );

      widget.chat.last = value;
      widget.chat.time = 'Сейчас';
    });

    controller.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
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
    final chat = widget.chat;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ContactPage(chat: chat),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: avatarColor(chat.avatar),
                child: Text(chat.avatar),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chat.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      chat.online ? 'В сети' : 'был(а) недавно',
                      style: const TextStyle(
                        fontSize: 11,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => showNotice(
              context,
              'Для реальных звонков подключим WebRTC',
            ),
            icon: const Icon(Icons.call, color: orange),
          ),
          IconButton(
            onPressed: () => showNotice(
              context,
              'Видеозвонки подключим через WebRTC',
            ),
            icon: const Icon(Icons.videocam, color: orange),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear') {
                setState(() => chat.messages.clear());
                chat.last = '';
              }
              if (value == 'info') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ContactPage(chat: chat),
                  ),
                );
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'info',
                child: Text('Информация'),
              ),
              PopupMenuItem(
                value: 'clear',
                child: Text('Очистить чат'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(14),
              itemCount: chat.messages.length,
              itemBuilder: (_, index) {
                final message = chat.messages[index];

                return MessageBubble(
                  key: ObjectKey(message),
                  message: message,
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 5, 8, 9),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => _attachments(context),
                    icon: const Icon(
                      Icons.attach_file,
                      color: muted,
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
                        fillColor: surface2,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(27),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  CircleAvatar(
                    backgroundColor: orange,
                    radius: 24,
                    child: IconButton(
                      onPressed: send,
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.black,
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

  void _attachments(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: surface,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              attachment(Icons.photo, 'Галерея', blue),
              attachment(Icons.camera_alt, 'Камера', orange),
              attachment(Icons.insert_drive_file, 'Документ', green),
              attachment(Icons.location_on, 'Геолокация', Colors.red),
              attachment(Icons.person, 'Контакт', Colors.purple),
              attachment(Icons.headphones, 'Аудио', Colors.teal),
            ],
          ),
        ),
      ),
    );
  }

  Widget attachment(IconData icon, String title, Color color) {
    return SizedBox(
      width: 85,
      child: Column(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: color.withOpacity(.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 7),
          Text(title, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

// =====================================================
// ANIMATED MESSAGE
// =====================================================

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
  });

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: message.mine
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutBack,
        builder: (_, value, child) {
          return Transform.scale(
            scale: value,
            alignment: message.mine
                ? Alignment.bottomRight
                : Alignment.bottomLeft,
            child: child,
          );
        },
        child: Container(
          constraints: const BoxConstraints(maxWidth: 290),
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.fromLTRB(13, 10, 11, 7),
          decoration: BoxDecoration(
            color: message.mine ? orange : surface2,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(17),
              topRight: const Radius.circular(17),
              bottomLeft: Radius.circular(message.mine ? 17 : 4),
              bottomRight: Radius.circular(message.mine ? 4 : 17),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  color: message.mine ? Colors.black : Colors.white,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                message.time,
                style: TextStyle(
                  fontSize: 10,
                  color: message.mine ? Colors.black54 : muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// CONTACTS
// =====================================================

class ContactsPage extends StatelessWidget {
  const ContactsPage({super.key, required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PrimaryButton(
          title: 'Создать новый контакт',
          onPressed: () => showNotice(
            context,
            'Добавление контактов подключим к серверу',
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Контакты',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...chats.map(
          (chat) => ListTile(
            leading: CircleAvatar(
              backgroundColor: avatarColor(chat.avatar),
              child: Text(chat.avatar),
            ),
            title: Text(chat.name),
            subtitle: Text(
              chat.online ? 'В сети' : 'Не в сети',
              style: const TextStyle(color: muted),
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ConversationPage(chat: chat),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// =====================================================
// NEW CHAT
// =====================================================

class NewChatPage extends StatelessWidget {
  const NewChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новый чат')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.group_add, color: orange),
            title: const Text('Новая группа'),
            onTap: () => showNotice(context, 'Создание группы'),
          ),
          ListTile(
            leading: const Icon(Icons.person_add, color: orange),
            title: const Text('Добавить контакт'),
            onTap: () => showNotice(context, 'Добавление контакта'),
          ),
          const Divider(),
          ...chats.map(
            (chat) => ListTile(
              leading: CircleAvatar(
                backgroundColor: avatarColor(chat.avatar),
                child: Text(chat.avatar),
              ),
              title: Text(chat.name),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ConversationPage(chat: chat),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// CALLS
// =====================================================

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Недавние звонки',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        ...chats.map(
          (chat) => ListTile(
            leading: CircleAvatar(
              backgroundColor: avatarColor(chat.avatar),
              child: Text(chat.avatar),
            ),
            title: Text(chat.name),
            subtitle: const Text(
              'История звонков',
              style: TextStyle(color: muted),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.call, color: orange),
              onPressed: () => showNotice(
                context,
                'Аудиозвонки подключим через WebRTC',
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// =====================================================
// PROFILE
// =====================================================

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: surface2,
            child: Icon(
              Icons.person,
              color: orange,
              size: 48,
            ),
          ),
        ),
        const SizedBox(height: 15),
        Center(
          child: Text(
            currentName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Center(
          child: Text(
            currentAbout,
            style: const TextStyle(color: muted),
          ),
        ),
        const SizedBox(height: 25),
        _item(context, Icons.person_outline, 'Мой профиль'),
        _item(context, Icons.lock_outline, 'Конфиденциальность'),
        _item(context, Icons.security, 'Безопасность'),
        _item(context, Icons.notifications_none, 'Уведомления'),
        _item(context, Icons.chat, 'Настройки чатов'),
        _item(context, Icons.storage, 'Данные и хранилище'),
        _item(context, Icons.help_outline, 'Помощь'),
        _item(context, Icons.info_outline, 'О приложении'),
      ],
    );
  }

  Widget _item(BuildContext context, IconData icon, String title) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: orange),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: muted),
      onTap: () => showNotice(context, title),
    );
  }
}

// =====================================================
// CONTACT PROFILE
// =====================================================

class ContactPage extends StatelessWidget {
  const ContactPage({super.key, required this.chat});

  final Chat chat;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Информация о контакте')),
      body: ListView(
        padding: const EdgeInsets.all(25),
        children: [
          CircleAvatar(
            radius: 52,
            backgroundColor: avatarColor(chat.avatar),
            child: Text(
              chat.avatar,
              style: const TextStyle(fontSize: 40),
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: Text(
              chat.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Center(
            child: Text(
              chat.online ? 'В сети' : 'Не в сети',
              style: const TextStyle(color: muted),
            ),
          ),
          const SizedBox(height: 30),
          const ListTile(
            leading: Icon(Icons.notifications, color: orange),
            title: Text('Уведомления'),
          ),
          const ListTile(
            leading: Icon(Icons.image, color: orange),
            title: Text('Медиафайлы'),
          ),
          const ListTile(
            leading: Icon(Icons.lock, color: orange),
            title: Text('Шифрование'),
          ),
          const ListTile(
            leading: Icon(Icons.block, color: Colors.red),
            title: Text('Заблокировать'),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// STORIES VIEWER
// =====================================================

class StoryPage extends StatefulWidget {
  const StoryPage({super.key, required this.name});

  final String name;

  @override
  State<StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<StoryPage>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..forward();

    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Navigator.pop(context);
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Text(
                widget.name,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: AnimatedBuilder(
                animation: controller,
                builder: (_, __) => LinearProgressIndicator(
                  value: controller.value,
                  backgroundColor: Colors.white24,
                  color: orange,
                ),
              ),
            ),
            Positioned(
              top: 28,
              left: 15,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// SEARCH
// =====================================================

class PochtaSearch extends SearchDelegate<Chat?> {
  @override
  String get searchFieldLabel => 'Поиск в Pochta';

  @override
  List<Widget> buildActions(BuildContext context) => [
        IconButton(
          onPressed: () => query = '',
          icon: const Icon(Icons.close),
        ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        onPressed: () => close(context, null),
        icon: const Icon(Icons.arrow_back),
      );

  @override
  Widget buildResults(BuildContext context) => results(context);

  @override
  Widget buildSuggestions(BuildContext context) => results(context);

  Widget results(BuildContext context) {
    final found = chats.where((chat) {
      return chat.name.toLowerCase().contains(query.toLowerCase()) ||
          chat.last.toLowerCase().contains(query.toLowerCase());
    }).toList();

    return ListView(
      children: found.map((chat) {
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: avatarColor(chat.avatar),
            child: Text(chat.avatar),
          ),
          title: Text(chat.name),
          subtitle: Text(chat.last),
          onTap: () => close(context, chat),
        );
      }).toList(),
    );
  }
}

// =====================================================
// HELPERS
// =====================================================

Color avatarColor(String value) {
  const colors = [
    Color(0xFF344A70),
    Color(0xFF665078),
    Color(0xFF80543D),
    Color(0xFF315D59),
    Color(0xFF665E39),
  ];

  if (value.isEmpty) return surface2;

  return colors[value.codeUnitAt(0) % colors.length];
}

void showNotice(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
      backgroundColor: surface2,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
