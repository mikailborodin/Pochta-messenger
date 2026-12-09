
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const PochtaApp());
}

// ======================================================
// POCHTA — BRAND DESIGN
// ======================================================

class PochtaColors {
  static const background = Color(0xFF080D1A);
  static const surface = Color(0xFF111827);
  static const surface2 = Color(0xFF202A3D);
  static const orange = Color(0xFFFF9800);
  static const orangeLight = Color(0xFFFFB52E);
  static const white = Color(0xFFFFFFFF);
  static const secondary = Color(0xFF9CA7BC);
  static const blue = Color(0xFF3478F6);
}

class PochtaApp extends StatelessWidget {
  const PochtaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'POCHTA',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: PochtaColors.background,
        fontFamily: 'SF Pro Display',
        colorScheme: const ColorScheme.dark(
          primary: PochtaColors.orange,
          surface: PochtaColors.surface,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// ======================================================
// AUTH GATE
// ======================================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        if (snapshot.hasData) {
          return const PochtaHome();
        }

        return const WelcomeScreen();
      },
    );
  }
}

// ======================================================
// SPLASH SCREEN
// ======================================================

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: PochtaLogo(size: 105),
      ),
    );
  }
}

// ======================================================
// BRAND LOGO
// ======================================================

class PochtaLogo extends StatelessWidget {
  final double size;

  const PochtaLogo({super.key, this.size = 80});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF172238),
        borderRadius: BorderRadius.circular(size * 0.25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: PochtaColors.orange.withOpacity(0.12),
            blurRadius: 25,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.mail_rounded,
            size: size * 0.72,
            color: const Color(0xFFE7EAF5),
          ),
          Positioned(
            top: size * 0.18,
            child: ClipPath(
              clipper: EnvelopeFlapClipper(),
              child: Container(
                width: size * 0.64,
                height: size * 0.38,
                color: PochtaColors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EnvelopeFlapClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// ======================================================
// WELCOME SCREEN
// ======================================================

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> fade;
  late Animation<Offset> slide;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    fade = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOut,
    );

    slide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutCubic,
      ),
    );

    controller.forward();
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
          Positioned(
            top: -140,
            left: -120,
            child: _glow(300, const Color(0xFF164A9A)),
          ),
          Positioned(
            bottom: -100,
            right: -120,
            child: _glow(330, PochtaColors.orange),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: fade,
              child: SlideTransition(
                position: slide,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      const Spacer(flex: 2),

                      const PochtaLogo(size: 145),

                      const SizedBox(height: 25),

                      const Text(
                        'Pochta',
                        style: TextStyle(
                          fontSize: 49,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Твои люди. Твои сообщения.\nТвой мир.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          height: 1.5,
                          color: PochtaColors.secondary,
                        ),
                      ),

                      const SizedBox(height: 22),

                      Container(
                        width: 170,
                        height: 3,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Colors.transparent,
                              PochtaColors.orange,
                              Colors.transparent,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const Spacer(flex: 2),

                      PochtaButton(
                        text: 'Начать',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PhoneScreen(),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 18),

                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PhoneScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Войти',
                          style: TextStyle(
                            color: PochtaColors.secondary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(0.30),
            color.withOpacity(0.0),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// PHONE AUTHENTICATION
// ======================================================

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final phoneController = TextEditingController();
  final codeController = TextEditingController();

  String? verificationId;
  bool loading = false;
  bool codeSent = false;

  Future<void> sendCode() async {
    final phone = phoneController.text.trim();

    if (phone.length < 8) {
      showMessage('Проверь номер телефона');
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,

        verificationCompleted: (credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
        },

        verificationFailed: (exception) {
          showMessage(exception.message ?? 'Ошибка авторизации');
        },

        codeSent: (id, token) {
          if (!mounted) return;

          setState(() {
            verificationId = id;
            codeSent = true;
            loading = false;
          });

          showMessage('Код подтверждения отправлен');
        },

        codeAutoRetrievalTimeout: (id) {
          verificationId = id;
        },

        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      showMessage('Не удалось отправить код: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  Future<void> verifyCode() async {
    if (verificationId == null || codeController.text.trim().isEmpty) {
      showMessage('Введите код из SMS');
      return;
    }

    setState(() => loading = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId!,
        smsCode: codeController.text.trim(),
      );

      final result =
          await FirebaseAuth.instance.signInWithCredential(credential);

      final user = result.user!;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'uid': user.uid,
        'phone': user.phoneNumber,
        'lastSeen': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      showMessage('Неверный код или ошибка входа');
    }

    if (mounted) setState(() => loading = false);
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 25),
            const PochtaLogo(size: 75),
            const SizedBox(height: 30),

            Text(
              codeSent ? 'Подтверждение' : 'Добро пожаловать',
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              codeSent
                  ? 'Введите код, отправленный на ваш номер'
                  : 'Введите номер телефона для входа в POCHTA',
              style: const TextStyle(
                color: PochtaColors.secondary,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 35),

            if (!codeSent)
              _field(
                controller: phoneController,
                hint: '+7 900 000 00 00',
                icon: Icons.phone_outlined,
                type: TextInputType.phone,
              )
            else
              _field(
                controller: codeController,
                hint: 'Код из SMS',
                icon: Icons.lock_outline,
                type: TextInputType.number,
              ),

            const SizedBox(height: 25),

            PochtaButton(
              text: loading
                  ? 'Подождите...'
                  : codeSent
                      ? 'Подтвердить'
                      : 'Продолжить',
              onTap: loading
                  ? null
                  : codeSent
                      ? verifyCode
                      : sendCode,
            ),

            if (codeSent)
              Center(
                child: TextButton(
                  onPressed: loading
                      ? null
                      : () {
                          setState(() {
                            codeSent = false;
                            codeController.clear();
                          });
                        },
                  child: const Text('Изменить номер'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required TextInputType type,
  }) {
    return TextField(
      controller: controller,
      keyboardType: type,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: PochtaColors.secondary),
        prefixIcon: Icon(icon, color: PochtaColors.orange),
        filled: true,
        fillColor: PochtaColors.surface2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

// ======================================================
// REUSABLE BUTTON
// ======================================================

class PochtaButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const PochtaButton({
    super.key,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: PochtaColors.orange,
          foregroundColor: Colors.black,
          disabledBackgroundColor: PochtaColors.surface2,
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// ======================================================
// MAIN APPLICATION
// ======================================================

class PochtaHome extends StatefulWidget {
  const PochtaHome({super.key});

  @override
  State<PochtaHome> createState() => _PochtaHomeState();
}

class _PochtaHomeState extends State<PochtaHome> {
  int selectedTab = 0;

  final screens = const [
    ChatsScreen(),
    ContactsScreen(),
    CallsScreen(),
    ProfileScreen(),
  ];

  final icons = const [
    Icons.chat_bubble_rounded,
    Icons.people_outline_rounded,
    Icons.call_outlined,
    Icons.person_outline_rounded,
  ];

  final labels = const [
    'Чаты',
    'Контакты',
    'Звонки',
    'Профиль',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: KeyedSubtree(
            key: ValueKey(selectedTab),
            child: screens[selectedTab],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(15, 5, 15, 10),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: const Color(0xFF171F30),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(4, (index) {
              final active = selectedTab == index;

              return GestureDetector(
                onTap: () => setState(() => selectedTab = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? PochtaColors.orange.withOpacity(0.10)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icons[index],
                        size: 23,
                        color: active
                            ? PochtaColors.orange
                            : PochtaColors.secondary,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        labels[index],
                        style: TextStyle(
                          fontSize: 10,
                          color: active
                              ? PochtaColors.orange
                              : PochtaColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// CHATS SCREEN
// ======================================================

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final searchController = TextEditingController();
  String search = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              const Text(
                'Чаты',
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NewChatScreen(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.edit_square,
                  color: PochtaColors.orange,
                  size: 27,
                ),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: TextField(
            controller: searchController,
            onChanged: (value) => setState(() => search = value),
            decoration: InputDecoration(
              hintText: 'Поиск',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: PochtaColors.surface2,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        const SizedBox(height: 17),

        const StoriesRow(),

        const Divider(color: Color(0xFF242D3C)),

        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('chats')
                .where('participants', arrayContains: uid)
                .orderBy('updatedAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Ошибка загрузки чатов'),
                );
              }

              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: PochtaColors.orange,
                  ),
                );
              }

              final docs = snapshot.data!.docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final name = (data['title'] ?? '').toString().toLowerCase();
                return name.contains(search.toLowerCase());
              }).toList();

              if (docs.isEmpty) {
                return const Center(
                  child: Text(
                    'Здесь появятся ваши переписки',
                    style: TextStyle(color: PochtaColors.secondary),
                  ),
                );
              }

              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final data = doc.data() as Map<String, dynamic>;

                  return ChatTile(
                    title: data['title'] ?? 'Пользователь',
                    message: data['lastMessage'] ?? '',
                    chatId: doc.id,
                    time: data['updatedAt'],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            chatId: doc.id,
                            title: data['title'] ?? 'Пользователь',
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ======================================================
// STORIES
// ======================================================

class StoriesRow extends StatelessWidget {
  const StoriesRow({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return SizedBox(
      height: 105,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('stories')
            .orderBy('createdAt', descending: true)
            .limit(20)
            .snapshots(),
        builder: (context, snapshot) {
          final stories = snapshot.data?.docs ?? [];

          return ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 13),
            children: [
              _story(
                'История',
                null,
                own: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CreateStoryScreen(),
                    ),
                  );
                },
              ),
              ...stories.map((doc) {
                final data = doc.data() as Map<String, dynamic>;

                if (data['uid'] == uid) {
                  return const SizedBox.shrink();
                }

                return _story(
                  data['name'] ?? 'Пользователь',
                  data['photoUrl'],
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: PochtaColors.surface,
                        title: Text(data['name'] ?? 'История'),
                        content: const Text(
                          'Просмотр историй будет подключён в модуле Stories.',
                        ),
                      ),
                    );
                  },
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _story(
    String name,
    String? photo, {
    bool own = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 73,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: own ? PochtaColors.blue : PochtaColors.orange,
                  width: 2,
                ),
              ),
              child: CircleAvatar(
                radius: 25,
                backgroundColor: PochtaColors.surface2,
                backgroundImage:
                    photo != null ? NetworkImage(photo) : null,
                child: photo == null
                    ? Icon(
                        own ? Icons.add : Icons.person,
                        color: PochtaColors.secondary,
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// CHAT TILE
// ======================================================

class ChatTile extends StatelessWidget {
  final String title;
  final String message;
  final String chatId;
  final dynamic time;
  final VoidCallback onTap;

  const ChatTile({
    super.key,
    required this.title,
    required this.message,
    required this.chatId,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
      leading: CircleAvatar(
        radius: 27,
        backgroundColor: PochtaColors.surface2,
        child: Text(
          title.isNotEmpty ? title[0].toUpperCase() : 'P',
          style: const TextStyle(
            color: PochtaColors.orange,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        message,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: PochtaColors.secondary),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: PochtaColors.secondary,
      ),
    );
  }
}

// ======================================================
// CHAT SCREEN
// ======================================================

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String title;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.title,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();

  Future<void> sendMessage() async {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final chat = FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatId);

    controller.clear();

    final batch = FirebaseFirestore.instance.batch();

    final message = chat.collection('messages').doc();

    batch.set(message, {
      'id': message.id,
      'senderId': uid,
      'text': text,
      'type': 'text',
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.update(chat, {
      'lastMessage': text,
      'updatedAt': FieldValue.serverTimestamp(),
      'lastSenderId': uid,
    });

    await batch.commit();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: PochtaColors.surface,
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.call, color: PochtaColors.orange),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.videocam_outlined,
                color: PochtaColors.orange),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(widget.chatId)
                  .collection('messages')
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: PochtaColors.orange,
                    ),
                  );
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(14),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final doc =
                        messages[messages.length - 1 - index];
                    final data = doc.data() as Map<String, dynamic>;
                    final mine = data['senderId'] == uid;

                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth:
                              MediaQuery.of(context).size.width * 0.78,
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: mine
                              ? PochtaColors.orange
                              : PochtaColors.surface2,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(19),
                            topRight: const Radius.circular(19),
                            bottomLeft: Radius.circular(mine ? 19 : 4),
                            bottomRight: Radius.circular(mine ? 4 : 19),
                          ),
                        ),
                        child: Text(
                          data['text'] ?? '',
                          style: TextStyle(
                            color: mine ? Colors.black : Colors.white,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 13),
            color: PochtaColors.background,
            child: Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.attach_file,
                    color: PochtaColors.secondary,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Сообщение...',
                      filled: true,
                      fillColor: PochtaColors.surface2,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 17,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: sendMessage,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: PochtaColors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.black,
                    ),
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

// ======================================================
// NEW CHAT
// ======================================================

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  final search = TextEditingController();

  Future<void> openChat(
    String uid,
    String name,
    String phone,
  ) async {
    final current = FirebaseAuth.instance.currentUser!.uid;

    if (uid == current) return;

    final ids = [current, uid]..sort();
    final chatId = ids.join('_');

    final ref =
        FirebaseFirestore.instance.collection('chats').doc(chatId);

    await ref.set({
      'participants': ids,
      'title': name,
      'lastMessage': '',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          chatId: chatId,
          title: name,
        ),
      ),
    );
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новый чат')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              controller: search,
              decoration: InputDecoration(
                hintText: 'Поиск по номеру телефона',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: PochtaColors.surface2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final users = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return (data['phone'] ?? '')
                      .toString()
                      .contains(search.text);
                }).toList();

                return ListView(
                  children: users.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final name = data['name'] ?? 'Пользователь';
                    final phone = data['phone'] ?? '';

                    return ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: PochtaColors.surface2,
                        child: Icon(Icons.person),
                      ),
                      title: Text(name),
                      subtitle: Text(phone),
                      onTap: () => openChat(
                        doc.id,
                        name,
                        phone,
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// CONTACTS
// ======================================================

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PochtaColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Контакты',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const Icon(
              Icons.people_outline,
              size: 75,
              color: PochtaColors.orange,
            ),
            const SizedBox(height: 15),
            const Text('Пользователи POCHTA'),
            const SizedBox(height: 15),
            Expanded(
              child: NewChatScreen(),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// CALLS
// ======================================================

class CallsScreen extends StatelessWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.call_outlined,
            color: PochtaColors.orange,
            size: 65,
          ),
          SizedBox(height: 15),
          Text(
            'Звонки',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Здесь будет история звонков',
            style: TextStyle(color: PochtaColors.secondary),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// PROFILE
// ======================================================

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};

        return Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const SizedBox(height: 25),
              const PochtaLogo(size: 75),
              const SizedBox(height: 20),
              const Text(
                'Профиль',
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              CircleAvatar(
                radius: 48,
                backgroundColor: PochtaColors.surface2,
                child: const Icon(Icons.person, size: 48),
              ),
              const SizedBox(height: 18),
              Text(
                data['name'] ?? 'Новый пользователь',
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                user.phoneNumber ?? '',
                style: const TextStyle(color: PochtaColors.secondary),
              ),
              const SizedBox(height: 30),
              ListTile(
                leading: const Icon(Icons.edit, color: PochtaColors.orange),
                title: const Text('Редактировать профиль'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(),
                    ),
                  );
                },
              ),
              const ListTile(
                leading: Icon(Icons.lock_outline, color: PochtaColors.orange),
                title: Text('Конфиденциальность'),
              ),
              const ListTile(
                leading: Icon(Icons.notifications_none,
                    color: PochtaColors.orange),
                title: Text('Уведомления'),
              ),
              const Spacer(),
              PochtaButton(
                text: 'Выйти из аккаунта',
                onTap: logout,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ======================================================
// EDIT PROFILE
// ======================================================

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final name = TextEditingController();
  bool loading = false;

  Future<void> save() async {
    final user = FirebaseAuth.instance.currentUser!;

    if (name.text.trim().isEmpty) return;

    setState(() => loading = true);

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'name': name.text.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (!mounted) return;

    setState(() => loading = false);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Редактировать профиль')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                hintText: 'Ваше имя',
                filled: true,
                fillColor: PochtaColors.surface2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            PochtaButton(
              text: loading ? 'Сохранение...' : 'Сохранить',
              onTap: loading ? null : save,
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// CREATE STORY
// ======================================================

class CreateStoryScreen extends StatelessWidget {
  const CreateStoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новая история')),
      body: const Center(
        child: Text(
          'Загрузка фотографий и видео будет добавлена '
          'в модуль Stories с Firebase Storage.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
