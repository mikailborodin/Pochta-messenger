import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
  runApp(const PochtaApp());
}

// ============================================================================
// 1. ЦВЕТОВАЯ ПАЛИТРА POCHTA
// ============================================================================
class PochtaColors {
  static const Color bgDeepNight = Color(0xFF040814);
  static const Color bgMidnight = Color(0xFF0A1128);
  static const Color bgGlowBlue = Color(0xFF103F9E);
  static const Color orangeStart = Color(0xFFFFA700);
  static const Color orangeEnd = Color(0xFFFF6200);
  static const Color electricBlue = Color(0xFF1D6FF2);
  static const Color electricBlueLight = Color(0xFF3B82F6);
  static const Color glassFillDark = Color(0xBA111D3B);
  static const Color incomingBubbleDark = Color(0xCC162340);
  static const Color glassBorderDark = Color(0x2EFFFFFF);
  static const Color onlineGreen = Color(0xFF22C55E);

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [orangeStart, orangeEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient storyRingGradient = LinearGradient(
    colors: [orangeStart, electricBlueLight],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );
}

class PochtaApp extends StatefulWidget {
  const PochtaApp({super.key});

  @override
  State<PochtaApp> createState() => _PochtaAppState();
}

class _PochtaAppState extends State<PochtaApp> {
  bool isDarkTheme = true;
  bool isAuthenticated = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POCHTA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: isDarkTheme ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor:
            isDarkTheme ? PochtaColors.bgDeepNight : const Color(0xFFF1F5F9),
        fontFamily: '.SF Pro Display',
        platform: TargetPlatform.iOS,
      ),
      home: isAuthenticated
          ? MainShellScreen(
              isDarkTheme: isDarkTheme,
              onThemeChanged: (val) => setState(() => isDarkTheme = val),
              onLogout: () => setState(() => isAuthenticated = false),
            )
          : WelcomeAuthScreen(
              onSuccessLogin: () => setState(() => isAuthenticated = true),
            ),
    );
  }
}

// ============================================================================
// 2. ВЕКТОРНЫЙ НОЧНОЙ ГОРОД С ОГНЯМИ И СВЕТОВЫМИ ПОТОКАМИ
// ============================================================================
class _NightCitySkylinePainter extends CustomPainter {
  final bool withHeroWaves;
  final bool withWaterReflection;

  _NightCitySkylinePainter({
    this.withHeroWaves = false,
    this.withWaterReflection = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF061029),
          Color(0xFF0C2763),
          Color(0xFF15387A),
          Color(0xFF060C1D),
        ],
        stops: [0.0, 0.45, 0.72, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), skyPaint);

    if (withHeroWaves) {
      final blueWave = Path()
        ..moveTo(-20, size.height * 0.25)
        ..cubicTo(
          size.width * 0.35,
          size.height * 0.12,
          size.width * 0.65,
          size.height * 0.55,
          size.width + 20,
          size.height * 0.36,
        )
        ..lineTo(size.width + 20, size.height * 0.52)
        ..cubicTo(
          size.width * 0.6,
          size.height * 0.68,
          size.width * 0.3,
          size.height * 0.26,
          -20,
          size.height * 0.42,
        )
        ..close();

      canvas.drawPath(
        blueWave,
        Paint()
          ..shader = LinearGradient(
            colors: [
              const Color(0xFF1D6FF2).withOpacity(0.45),
              const Color(0xFF60A5FA).withOpacity(0.15),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );

      final orangeWave = Path()
        ..moveTo(-20, size.height * 0.62)
        ..quadraticBezierTo(
          size.width * 0.48,
          size.height * 0.45,
          size.width + 20,
          size.height * 0.64,
        )
        ..lineTo(size.width + 20, size.height * 0.72)
        ..quadraticBezierTo(
          size.width * 0.48,
          size.height * 0.56,
          -20,
          size.height * 0.74,
        )
        ..close();

      canvas.drawPath(
        orangeWave,
        Paint()
          ..shader = LinearGradient(
            colors: [
              PochtaColors.orangeEnd.withOpacity(0.42),
              PochtaColors.orangeStart.withOpacity(0.18),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      );
    }

    final horizonY =
        withWaterReflection ? size.height * 0.78 : size.height * 0.96;
    final horizonGlow = Paint()
      ..shader = RadialGradient(
        center: Alignment(0, withWaterReflection ? 0.52 : 0.85),
        radius: 0.75,
        colors: [
          const Color(0xFFFF7A00).withOpacity(0.42),
          const Color(0xFF1D6FF2).withOpacity(0.22),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), horizonGlow);

    final buildings = [
      [0.02, 0.24, 0.08],
      [0.11, 0.34, 0.09],
      [0.21, 0.20, 0.07],
      [0.29, 0.41, 0.09],
      [0.39, 0.28, 0.08],
      [0.48, 0.37, 0.09],
      [0.58, 0.44, 0.09],
      [0.68, 0.26, 0.08],
      [0.77, 0.35, 0.09],
      [0.87, 0.23, 0.09],
    ];

    final buildingPaint = Paint()..color = const Color(0xFF040814);
    final warmWindow = Paint()..color = const Color(0xFFFFC857).withOpacity(0.85);
    final coolWindow = Paint()..color = const Color(0xFF93C5FD).withOpacity(0.75);

    for (int idx = 0; idx < buildings.length; idx++) {
      final b = buildings[idx];
      final x = size.width * b[0];
      final h = size.height * b[1];
      final w = size.width * b[2];
      final top = horizonY - h;

      canvas.drawRect(Rect.fromLTWH(x, top, w, h), buildingPaint);

      if (idx == 3 || idx == 6) {
        canvas.drawRect(
          Rect.fromLTWH(x + w * 0.46, top - h * 0.14, 2, h * 0.14),
          buildingPaint,
        );
      }

      final cols = math.max(2, (w / 5).floor());
      final rows = math.max(4, (h / 7).floor());
      for (int r = 1; r < rows - 1; r++) {
        for (int c = 1; c < cols; c++) {
          final seed = (idx * 31 + r * 17 + c * 13) % 11;
          if (seed < 5) {
            final wx = x + c * (w / cols);
            final wy = top + r * (h / rows);
            canvas.drawRect(
              Rect.fromLTWH(wx, wy, 2.0, 2.6),
              seed % 2 == 0 ? warmWindow : coolWindow,
            );
          }
        }
      }
    }

    if (withWaterReflection) {
      final waterRect =
          Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY);
      final waterPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF07122B), Color(0xFF03060F)],
        ).createShader(waterRect);
      canvas.drawRect(waterRect, waterPaint);

      for (int i = 0; i < 26; i++) {
        final rx = (size.width / 26) * i + 3;
        final ry = horizonY + 3 + (i % 5) * 4.5;
        final isWarm = i % 3 != 0;
        canvas.drawLine(
          Offset(rx, ry),
          Offset(rx, ry + 8 + (i % 4) * 3),
          Paint()
            ..color = (isWarm
                    ? const Color(0xFFFF9E00)
                    : const Color(0xFF3B82F6))
                .withOpacity(0.55)
            ..strokeWidth = 1.6,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// 3. АТМОСФЕРНЫЙ ФОН ОСНОВНЫХ ЭКРАНОВ С УЗОРОМ В ЧАТЕ
// ============================================================================
class PochtaAmbientBackground extends StatelessWidget {
  final Widget child;
  final bool showChatPattern;

  const PochtaAmbientBackground({
    super.key,
    required this.child,
    this.showChatPattern = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!isDark) {
      return Container(color: const Color(0xFFF3F6FC), child: child);
    }

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ScreenAmbientPainter(showChatPattern: showChatPattern),
          ),
        ),
        child,
      ],
    );
  }
}

class _ScreenAmbientPainter extends CustomPainter {
  final bool showChatPattern;
  _ScreenAmbientPainter({required this.showChatPattern});

  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF07122E), Color(0xFF040814), Color(0xFF081430)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), basePaint);

    final blueGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.5, -0.8),
        radius: 0.95,
        colors: [const Color(0xFF1A56DB).withOpacity(0.28), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), blueGlow);

    final amberGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.15, 0.92),
        radius: 0.65,
        colors: [PochtaColors.orangeEnd.withOpacity(0.18), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), amberGlow);

    if (showChatPattern) {
      final stroke = Paint()
        ..color = Colors.white.withOpacity(0.035)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;

      const stepX = 58.0;
      const stepY = 58.0;
      for (double y = 20; y < size.height; y += stepY) {
        for (double x = 16; x < size.width; x += stepX) {
          canvas.save();
          canvas.translate(x + ((y ~/ stepY) % 2) * 24, y);
          canvas.rotate(((x + y) % 3 - 1) * 0.25);

          final env = RRect.fromRectAndRadius(
            const Rect.fromLTWH(-10, -7, 20, 14),
            const Radius.circular(3),
          );
          canvas.drawRRect(env, stroke);
          final flap = Path()
            ..moveTo(-9, -6)
            ..lineTo(0, 1)
            ..lineTo(9, -6);
          canvas.drawPath(flap, stroke);

          canvas.restore();
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// 4. СТИЛИЗОВАННЫЙ ПОРТРЕТНЫЙ АВАТАР
// ============================================================================
class PochtaStylizedAvatar extends StatelessWidget {
  final String initials;
  final List<Color> gradientColors;
  final double radius;

  const PochtaStylizedAvatar({
    super.key,
    required this.initials,
    required this.gradientColors,
    this.radius = 26,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.22), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: -radius * 0.15,
            child: Icon(
              Icons.person_rounded,
              size: radius * 1.45,
              color: Colors.white.withOpacity(0.18),
            ),
          ),
          Text(
            initials,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: radius * 0.68,
              letterSpacing: -0.3,
              shadows: const [
                Shadow(
                  color: Colors.black38,
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 5. ОБЪЁМНЫЙ 3D-ЛОГОТИП POCHTA
// ============================================================================
class PochtaLogo extends StatelessWidget {
  final double size;
  const PochtaLogo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.27),
        gradient: const LinearGradient(
          colors: [Color(0xFF2164E8), Color(0xFF0A225E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: PochtaColors.orangeEnd.withOpacity(0.65),
            blurRadius: size * 0.42,
            offset: Offset(0, size * 0.16),
          ),
          BoxShadow(
            color: PochtaColors.electricBlueLight.withOpacity(0.55),
            blurRadius: size * 0.35,
            offset: Offset(0, -size * 0.08),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.38), width: 1.6),
      ),
      child: CustomPaint(painter: _Pochta3DEnvelopePainter()),
    );
  }
}

class _Pochta3DEnvelopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final padX = size.width * 0.19;
    final padY = size.height * 0.26;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTRB(padX, padY, size.width - padX, size.height - padY),
      Radius.circular(size.width * 0.08),
    );

    canvas.drawRRect(
      rect.shift(const Offset(0, 3)),
      Paint()
        ..color = Colors.black.withOpacity(0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFCBD9F8)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect.outerRect);
    canvas.drawRRect(rect, bodyPaint);

    final foldPaint = Paint()
      ..color = const Color(0xFF94B0E8).withOpacity(0.45)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(rect.left + 3, rect.bottom - 3),
      Offset(size.width * 0.38, size.height * 0.50),
      foldPaint,
    );
    canvas.drawLine(
      Offset(rect.right - 3, rect.bottom - 3),
      Offset(size.width * 0.62, size.height * 0.50),
      foldPaint,
    );

    final flapShadow = Path()
      ..moveTo(rect.left + 2, rect.top + 4)
      ..lineTo(size.width / 2, size.height * 0.57)
      ..lineTo(rect.right - 2, rect.top + 4)
      ..close();
    canvas.drawPath(
      flapShadow,
      Paint()
        ..color = Colors.black.withOpacity(0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    final flapPath = Path()
      ..moveTo(rect.left + 1.5, rect.top + 1.5)
      ..lineTo(size.width / 2, size.height * 0.54)
      ..lineTo(rect.right - 1.5, rect.top + 1.5)
      ..close();

    final flapPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFB703), Color(0xFFFF6B00)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect.outerRect);
    canvas.drawPath(flapPath, flapPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// 6. ЭКРАН ПРИВЕТСТВИЯ И АВТОРИЗАЦИИ
// ============================================================================
class WelcomeAuthScreen extends StatefulWidget {
  final VoidCallback onSuccessLogin;
  const WelcomeAuthScreen({super.key, required this.onSuccessLogin});

  @override
  State<WelcomeAuthScreen> createState() => _WelcomeAuthScreenState();
}

class _WelcomeAuthScreenState extends State<WelcomeAuthScreen> {
  int step = 0;
  final TextEditingController phoneCtrl =
      TextEditingController(text: '+7 999 000-03-09');
  final TextEditingController codeCtrl = TextEditingController(text: '2026');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PochtaColors.bgDeepNight,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _NightCitySkylinePainter(
                withHeroWaves: true,
                withWaterReflection: false,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  const PochtaLogo(size: 106),
                  const SizedBox(height: 24),
                  const Text(
                    'Pochta',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.8,
                      shadows: [
                        Shadow(
                          color: Colors.black45,
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Твои люди. Твои сообщения. Твой мир.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFFE2E8F0),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Spacer(flex: 3),
                  if (step == 0) ...[
                    _OrangePillButton(
                      label: 'Начать',
                      onTap: () => setState(() => step = 1),
                    ),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: () => setState(() => step = 1),
                      child: const Text(
                        'Войти',
                        style: TextStyle(
                          color: Color(0xFF60A5FA),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ] else if (step == 1) ...[
                    _GlassInputBox(
                      controller: phoneCtrl,
                      hint: 'Номер телефона',
                      icon: Icons.phone_iphone_rounded,
                    ),
                    const SizedBox(height: 16),
                    _OrangePillButton(
                      label: 'Получить код',
                      onTap: () => setState(() => step = 2),
                    ),
                  ] else ...[
                    const Text(
                      'Введите код из SMS (тестовый код: 2026)',
                      style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    _GlassInputBox(
                      controller: codeCtrl,
                      hint: 'Код подтверждения',
                      icon: Icons.lock_outline_rounded,
                    ),
                    const SizedBox(height: 16),
                    _OrangePillButton(
                      label: 'Подтвердить и войти',
                      onTap: widget.onSuccessLogin,
                    ),
                  ],
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrangePillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _OrangePillButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: PochtaColors.orangeGradient,
          borderRadius: BorderRadius.circular(27),
          border: Border.all(color: Colors.white.withOpacity(0.28), width: 1),
          boxShadow: [
            BoxShadow(
              color: PochtaColors.orangeEnd.withOpacity(0.5),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _GlassInputBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  const _GlassInputBox({
    required this.controller,
    required this.hint,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: PochtaColors.glassFillDark,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: PochtaColors.glassBorderDark),
          ),
          child: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              border: InputBorder.none,
              icon: Icon(icon, color: PochtaColors.orangeStart),
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFF64748B)),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 7. МОДЕЛИ ДАННЫХ ЧАТОВ И СООБЩЕНИЙ
// ============================================================================
class ChatMessage {
  final String id;
  final String text;
  final String time;
  final bool isMe;
  final bool isRead;
  final bool isVoice;
  final String? voiceDuration;
  final bool hasCityPhoto;
  final List<String> reactions;

  ChatMessage({
    required this.id,
    required this.text,
    required this.time,
    required this.isMe,
    this.isRead = true,
    this.isVoice = false,
    this.voiceDuration,
    this.hasCityPhoto = false,
    List<String>? reactions,
  }) : reactions = reactions ?? [];
}

class ChatThread {
  final String id;
  final String name;
  final String initials;
  final List<Color> avatarGradient;
  final String status;
  final bool isOnline;
  String lastMessage;
  String lastTime;
  int unreadCount;
  final List<ChatMessage> messages;

  ChatThread({
    required this.id,
    required this.name,
    required this.initials,
    required this.avatarGradient,
    required this.status,
    required this.isOnline,
    required this.lastMessage,
    required this.lastTime,
    required this.unreadCount,
    required this.messages,
  });
}

// ============================================================================
// 8. ГЛАВНЫЙ КОНТЕЙНЕР С ПЛАВАЮЩИМ ДОКОМ (IOS LIQUID GLASS)
// ============================================================================
class MainShellScreen extends StatefulWidget {
  final bool isDarkTheme;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onLogout;

  const MainShellScreen({
    super.key,
    required this.isDarkTheme,
    required this.onThemeChanged,
    required this.onLogout,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int navIndex = 0;

  late final List<ChatThread> chats = [
    ChatThread(
      id: 'alina',
      name: 'Алина ❤️',
      initials: 'А',
      avatarGradient: const [Color(0xFFEC4899), Color(0xFF831843)],
      status: 'Онлайн',
      isOnline: true,
      lastMessage: 'Я скучаю по тебе...',
      lastTime: '21:45',
      unreadCount: 2,
      messages: [
        ChatMessage(
          id: 'm1',
          text: 'Я скучаю по тебе...',
          time: '21:40',
          isMe: false,
        ),
        ChatMessage(
          id: 'm2',
          text: 'Я тоже ❤️',
          time: '21:42',
          isMe: true,
        ),
        ChatMessage(
          id: 'm3',
          text: 'Скоро увидимся?',
          time: '21:43',
          isMe: false,
        ),
        ChatMessage(
          id: 'm4',
          text: 'Обязательно ❤️',
          time: '21:45',
          isMe: true,
        ),
        ChatMessage(
          id: 'm5',
          text: '',
          time: '21:47',
          isMe: false,
          hasCityPhoto: true,
          reactions: ['❤️', '❤️'],
        ),
        ChatMessage(
          id: 'm6',
          text: '',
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
      initials: 'Р',
      avatarGradient: const [Color(0xFF2563EB), Color(0xFF1E3A8A)],
      status: 'Был(а) недавно',
      isOnline: true,
      lastMessage: 'Отлично, брат!',
      lastTime: '20:32',
      unreadCount: 1,
      messages: [
        ChatMessage(
          id: 'r1',
          text: 'Запустили новый сервер POCHTA?',
          time: '20:30',
          isMe: true,
        ),
        ChatMessage(
          id: 'r2',
          text: 'Отлично, брат!',
          time: '20:32',
          isMe: false,
        ),
      ],
    ),
    ChatThread(
      id: 'madina',
      name: 'Мадина',
      initials: 'М',
      avatarGradient: const [Color(0xFF8B5CF6), Color(0xFF4C1D95)],
      status: 'Онлайн',
      isOnline: false,
      lastMessage: 'Хорошо, спасибо!',
      lastTime: '19:18',
      unreadCount: 0,
      messages: [
        ChatMessage(
          id: 'md1',
          text: 'Хорошо, спасибо!',
          time: '19:18',
          isMe: false,
        ),
      ],
    ),
    ChatThread(
      id: 'artur',
      name: 'Артур',
      initials: 'А',
      avatarGradient: const [Color(0xFF10B981), Color(0xFF064E3B)],
      status: 'Был(а) в 18:10',
      isOnline: false,
      lastMessage: 'Давай встретимся?',
      lastTime: '17:50',
      unreadCount: 0,
      messages: [
        ChatMessage(
          id: 'ar1',
          text: 'Давай встретимся?',
          time: '17:50',
          isMe: false,
        ),
      ],
    ),
    ChatThread(
      id: 'family',
      name: 'Семья',
      initials: 'С',
      avatarGradient: const [Color(0xFFF59E0B), Color(0xFF92400E)],
      status: '5 участников',
      isOnline: false,
      lastMessage: 'Фото',
      lastTime: '15:27',
      unreadCount: 0,
      messages: [
        ChatMessage(
          id: 'f1',
          text: 'Ждём всех на ужин в воскресенье!',
          time: '15:27',
          isMe: false,
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final totalUnread =
        chats.fold<int>(0, (sum, item) => sum + item.unreadCount);

    final pages = [
      ChatsListTab(
        chats: chats,
        onOpenChat: (chat) async {
          setState(() => chat.unreadCount = 0);
          await Navigator.of(context).push(
            CupertinoPageRoute(builder: (_) => ChatRoomScreen(chat: chat)),
          );
          setState(() {});
        },
      ),
      ContactsTab(
        chats: chats,
        onStartCall: (name, isVideo) => _openCallScreen(name, isVideo),
      ),
      CallsTab(
        onStartCall: (name, isVideo) => _openCallScreen(name, isVideo),
      ),
      ProfileTab(
        isDarkTheme: widget.isDarkTheme,
        onThemeChanged: widget.onThemeChanged,
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: PochtaAmbientBackground(child: pages[navIndex]),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(34),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
              child: Container(
                height: 68,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: widget.isDarkTheme
                        ? [
                            const Color(0xFF1D2F59).withOpacity(0.78),
                            const Color(0xFF0C152B).withOpacity(0.88),
                          ]
                        : [
                            Colors.white.withOpacity(0.92),
                            Colors.white.withOpacity(0.85),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(
                    color: widget.isDarkTheme
                        ? Colors.white.withOpacity(0.22)
                        : Colors.black12,
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.55),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _buildNavItem(
                      0,
                      'Чаты',
                      Icons.chat_bubble_outline_rounded,
                      Icons.chat_bubble_rounded,
                      badge: totalUnread,
                    ),
                    _buildNavItem(
                      1,
                      'Контакты',
                      Icons.people_outline_rounded,
                      Icons.people_alt_rounded,
                    ),
                    _buildNavItem(
                      2,
                      'Звонки',
                      Icons.call_outlined,
                      Icons.call_rounded,
                    ),
                    _buildNavItem(
                      3,
                      'Профиль',
                      Icons.person_outline_rounded,
                      Icons.person_rounded,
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

  Widget _buildNavItem(
    int index,
    String label,
    IconData outlineIcon,
    IconData filledIcon, {
    int badge = 0,
  }) {
    final active = navIndex == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => navIndex = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: active
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withOpacity(0.16),
                      Colors.white.withOpacity(0.05),
                    ],
                  )
                : null,
            border: active
                ? Border.all(color: Colors.white.withOpacity(0.16), width: 0.8)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    active ? filledIcon : outlineIcon,
                    size: 22,
                    color: active
                        ? PochtaColors.orangeStart
                        : const Color(0xFF94A3B8),
                  ),
                  if (badge > 0 && !active)
                    Positioned(
                      right: -8,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: PochtaColors.electricBlue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$badge',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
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
                  color: active
                      ? PochtaColors.orangeStart
                      : const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openCallScreen(String name, bool isVideo) {
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => ActiveCallScreen(peerName: name, isVideo: isVideo),
      ),
    );
  }
}

// ============================================================================
// 9. ВКЛАДКА «ЧАТЫ»
// ============================================================================
class ChatsListTab extends StatefulWidget {
  final List<ChatThread> chats;
  final ValueChanged<ChatThread> onOpenChat;

  const ChatsListTab({
    super.key,
    required this.chats,
    required this.onOpenChat,
  });

  @override
  State<ChatsListTab> createState() => _ChatsListTabState();
}

class _ChatsListTabState extends State<ChatsListTab> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = widget.chats
        .where((c) =>
            c.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
            c.lastMessage.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Чаты',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black,
                    letterSpacing: -0.6,
                  ),
                ),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: PochtaColors.glassFillDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: PochtaColors.glassBorderDark),
                  ),
                  child: const Icon(
                    Icons.edit_square,
                    color: PochtaColors.orangeStart,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xB3111C38)
                    : Colors.black.withOpacity(0.06),
                borderRadius: BorderRadius.circular(21),
                border: Border.all(color: PochtaColors.glassBorderDark),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Color(0xFF94A3B8), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => searchQuery = v),
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontSize: 15,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Поиск',
                        hintStyle: TextStyle(color: Color(0xFF64748B)),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          SizedBox(
            height: 86,
            child: ListView(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _StoryAvatarItem(
                  name: 'Истории',
                  initials: 'И',
                  gradientColors: const [Color(0xFF334155), Color(0xFF0F172A)],
                  isAddButton: true,
                  onTap: () => _showStoryDialog(context, 'Ваша история',
                      'Нажмите, чтобы опубликовать фото или видео в POCHTA Stories.'),
                ),
                ...widget.chats.take(4).map(
                      (c) => _StoryAvatarItem(
                        name: c.name.split(' ').first,
                        initials: c.initials,
                        gradientColors: c.avatarGradient,
                        onTap: () => _showStoryDialog(
                            context, c.name, 'Активная история • 15 мин назад'),
                      ),
                    ),
              ],
            ),
          ),

          const Divider(color: Color(0x1AFFFFFF), height: 10),

          Expanded(
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 100),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const Padding(
                padding: EdgeInsets.only(left: 76, right: 12),
                child: Divider(color: Color(0x16FFFFFF), height: 1),
              ),
              itemBuilder: (context, index) {
                final chat = filtered[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => widget.onOpenChat(chat),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Row(
                      children: [
                        Stack(
                          children: [
                            PochtaStylizedAvatar(
                              initials: chat.initials,
                              gradientColors: chat.avatarGradient,
                              radius: 26,
                            ),
                            if (chat.isOnline)
                              Positioned(
                                right: 1,
                                bottom: 1,
                                child: Container(
                                  width: 13,
                                  height: 13,
                                  decoration: BoxDecoration(
                                    color: PochtaColors.onlineGreen,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: PochtaColors.bgDeepNight,
                                      width: 2,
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    chat.name,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          isDark ? Colors.white : Colors.black,
                                    ),
                                  ),
                                  Text(
                                    chat.lastTime,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      chat.lastMessage,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ),
                                  if (chat.unreadCount > 0)
                                    Container(
                                      margin: const EdgeInsets.only(left: 8),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: PochtaColors.electricBlue,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: PochtaColors.electricBlue
                                                .withOpacity(0.5),
                                            blurRadius: 8,
                                          ),
                                        ],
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

  void _showStoryDialog(BuildContext context, String title, String subtitle) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: PochtaColors.bgMidnight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(subtitle, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть',
                style: TextStyle(color: PochtaColors.orangeStart)),
          ),
        ],
      ),
    );
  }
}

class _StoryAvatarItem extends StatelessWidget {
  final String name;
  final String initials;
  final List<Color> gradientColors;
  final bool isAddButton;
  final VoidCallback onTap;

  const _StoryAvatarItem({
    required this.name,
    required this.initials,
    required this.gradientColors,
    this.isAddButton = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isAddButton
                        ? null
                        : PochtaColors.storyRingGradient,
                    border: isAddButton
                        ? Border.all(color: Colors.white24, width: 1.5)
                        : null,
                  ),
                  child: PochtaStylizedAvatar(
                    initials: initials,
                    gradientColors: gradientColors,
                    radius: 25,
                  ),
                ),
                if (isAddButton)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: PochtaColors.electricBlue,
                        shape: BoxShape.circle,
                      ),
                      child:
                          const Icon(Icons.add, color: Colors.white, size: 14),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: const TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 10. ЭКРАН ДИАЛОГА
// ============================================================================
class ChatRoomScreen extends StatefulWidget {
  final ChatThread chat;
  const ChatRoomScreen({super.key, required this.chat});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController inputCtrl = TextEditingController();
  bool isVoicePlaying = false;
  double voiceProgress = 0.35;
  Timer? _voiceTimer;

  void _toggleVoicePlay() {
    setState(() => isVoicePlaying = !isVoicePlaying);
    if (isVoicePlaying) {
      _voiceTimer = Timer.periodic(const Duration(milliseconds: 120), (t) {
        setState(() {
          voiceProgress += 0.04;
          if (voiceProgress >= 1.0) {
            voiceProgress = 0.0;
            isVoicePlaying = false;
            t.cancel();
          }
        });
      });
    } else {
      _voiceTimer?.cancel();
    }
  }

  void _sendMessage() {
    final text = inputCtrl.text.trim();
    if (text.isEmpty) return;

    final now = TimeOfDay.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      widget.chat.messages.add(
        ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: text,
          time: timeStr,
          isMe: true,
        ),
      );
      widget.chat.lastMessage = text;
      widget.chat.lastTime = timeStr;
      inputCtrl.clear();
    });
  }

  @override
  void dispose() {
    _voiceTimer?.cancel();
    inputCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PochtaColors.bgDeepNight,
      appBar: AppBar(
        backgroundColor: PochtaColors.bgMidnight.withOpacity(0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            PochtaStylizedAvatar(
              initials: widget.chat.initials,
              gradientColors: widget.chat.avatarGradient,
              radius: 19,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.chat.name,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
                Text(
                  widget.chat.status,
                  style: TextStyle(
                    fontSize: 12,
                    color: widget.chat.isOnline
                        ? PochtaColors.onlineGreen
                        : const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_outlined, color: Color(0xFF60A5FA)),
            onPressed: () => Navigator.push(
              context,
              CupertinoPageRoute(
                builder: (_) => ActiveCallScreen(
                    peerName: widget.chat.name,
                    avatarGradient: widget.chat.avatarGradient,
                    isVideo: false),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.videocam_outlined, color: Color(0xFF60A5FA)),
            onPressed: () => Navigator.push(
              context,
              CupertinoPageRoute(
                builder: (_) => ActiveCallScreen(
                    peerName: widget.chat.name,
                    avatarGradient: widget.chat.avatarGradient,
                    isVideo: true),
              ),
            ),
          ),
        ],
      ),
      body: PochtaAmbientBackground(
        showChatPattern: true,
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                itemCount: widget.chat.messages.length,
                itemBuilder: (context, index) {
                  final msg = widget.chat.messages[index];
                  return GestureDetector(
                    onDoubleTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => msg.reactions.add('❤️'));
                    },
                    child: Align(
                      alignment: msg.isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: msg.isMe
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          if (msg.hasCityPhoto)
                            _CityPhotoBubble(time: msg.time)
                          else if (msg.isVoice)
                            _VoiceBubble(
                              isPlaying: isVoicePlaying,
                              progress: voiceProgress,
                              duration: msg.voiceDuration ?? '0:12',
                              onTap: _toggleVoicePlay,
                            )
                          else
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.74,
                              ),
                              decoration: BoxDecoration(
                                gradient: msg.isMe
                                    ? PochtaColors.orangeGradient
                                    : null,
                                color: msg.isMe
                                    ? null
                                    : PochtaColors.incomingBubbleDark,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(20),
                                  topRight: const Radius.circular(20),
                                  bottomLeft:
                                      Radius.circular(msg.isMe ? 20 : 4),
                                  bottomRight:
                                      Radius.circular(msg.isMe ? 4 : 20),
                                ),
                                boxShadow: msg.isMe
                                    ? [
                                        BoxShadow(
                                          color: PochtaColors.orangeEnd
                                              .withOpacity(0.32),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                                border: msg.isMe
                                    ? Border.all(
                                        color: Colors.white.withOpacity(0.22),
                                        width: 0.8)
                                    : Border.all(
                                        color: PochtaColors.glassBorderDark),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Flexible(
                                    child: Text(
                                      msg.text,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    msg.time,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white.withOpacity(0.75),
                                    ),
                                  ),
                                  if (msg.isMe) ...[
                                    const SizedBox(width: 4),
                                    const Icon(Icons.done_all_rounded,
                                        size: 15, color: Colors.white),
                                  ],
                                ],
                              ),
                            ),
                          if (msg.reactions.isNotEmpty)
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 6, left: 4),
                              child: Wrap(
                                spacing: 4,
                                children: msg.reactions
                                    .map((r) => Text(r,
                                        style: const TextStyle(fontSize: 15)))
                                    .toList(),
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
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                color: PochtaColors.bgMidnight.withOpacity(0.95),
                child: Row(
                  children: [
                    const Icon(Icons.attach_file_rounded,
                        color: Color(0xFF94A3B8), size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF131F3D),
                          borderRadius: BorderRadius.circular(22),
                          border:
                              Border.all(color: PochtaColors.glassBorderDark),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: inputCtrl,
                                onSubmitted: (_) => _sendMessage(),
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 15),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  hintText: 'Сообщение...',
                                  hintStyle:
                                      TextStyle(color: Color(0xFF64748B)),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const Icon(Icons.sentiment_satisfied_alt_rounded,
                                color: Color(0xFF94A3B8), size: 22),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _sendMessage,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: PochtaColors.orangeGradient,
                          boxShadow: [
                            BoxShadow(
                              color: PochtaColors.orangeEnd.withOpacity(0.45),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.send_rounded,
                            color: Colors.white, size: 20),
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
}

class _CityPhotoBubble extends StatelessWidget {
  final String time;
  const _CityPhotoBubble({required this.time});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      width: 248,
      height: 144,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _NightCitySkylinePainter(
                withHeroWaves: false,
                withWaterReflection: true,
              ),
            ),
            Positioned(
              right: 10,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(time,
                    style: const TextStyle(color: Colors.white, fontSize: 11)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceBubble extends StatelessWidget {
  final bool isPlaying;
  final double progress;
  final String duration;
  final VoidCallback onTap;

  const _VoiceBubble({
    required this.isPlaying,
    required this.progress,
    required this.duration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const bars = [
      0.3, 0.5, 0.9, 0.6, 1.0, 0.4, 0.8, 0.7, 0.3, 0.6, 0.9, 0.5, 0.4, 0.7,
      0.8, 0.3, 0.5, 0.6, 0.4, 0.3
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: PochtaColors.incomingBubbleDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: PochtaColors.glassBorderDark),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: onTap,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        PochtaColors.electricBlueLight,
                        PochtaColors.electricBlue,
                      ],
                    ),
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Row(
                children: List.generate(bars.length, (i) {
                  final active = (i / bars.length) <= progress;
                  return Container(
                    width: 2.5,
                    height: 22 * bars[i],
                    margin: const EdgeInsets.symmetric(horizontal: 1.3),
                    decoration: BoxDecoration(
                      color: active
                          ? PochtaColors.electricBlueLight
                          : Colors.white38,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              ),
              const SizedBox(width: 10),
              Text(duration,
                  style:
                      const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: PochtaColors.glassFillDark,
            border: Border.all(color: PochtaColors.glassBorderDark),
          ),
          child: const Icon(Icons.download_rounded,
              color: Color(0xFF94A3B8), size: 17),
        ),
      ],
    );
  }
}

// ============================================================================
// 11. ВКЛАДКИ КОНТАКТЫ, ЗВОНКИ И ПРОФИЛЬ ИЛЬЯСА
// ============================================================================
class ContactsTab extends StatelessWidget {
  final List<ChatThread> chats;
  final void Function(String name, bool isVideo) onStartCall;

  const ContactsTab({
    super.key,
    required this.chats,
    required this.onStartCall,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Контакты',
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 16),
          ...chats.map(
            (c) => ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              leading: PochtaStylizedAvatar(
                initials: c.initials,
                gradientColors: c.avatarGradient,
                radius: 22,
              ),
              title: Text(c.name, style: const TextStyle(color: Colors.white)),
              subtitle: Text(c.status,
                  style: const TextStyle(color: Color(0xFF94A3B8))),
              trailing: IconButton(
                icon: const Icon(Icons.call_outlined,
                    color: PochtaColors.orangeStart),
                onPressed: () => onStartCall(c.name, false),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CallsTab extends StatelessWidget {
  final void Function(String name, bool isVideo) onStartCall;
  const CallsTab({super.key, required this.onStartCall});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Звонки',
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 16),
          ListTile(
            leading: const PochtaStylizedAvatar(
              initials: 'А',
              gradientColors: [Color(0xFFEC4899), Color(0xFF831843)],
              radius: 22,
            ),
            title:
                const Text('Алина ❤️', style: TextStyle(color: Colors.white)),
            subtitle: const Text('Входящий видеозвонок • Вчера, 22:15',
                style: TextStyle(color: Color(0xFF94A3B8))),
            trailing: IconButton(
              icon: const Icon(Icons.videocam_outlined,
                  color: PochtaColors.electricBlueLight),
              onPressed: () => onStartCall('Алина ❤️', true),
            ),
          ),
          ListTile(
            leading: const PochtaStylizedAvatar(
              initials: 'Р',
              gradientColors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
              radius: 22,
            ),
            title: const Text('Руслан', style: TextStyle(color: Colors.white)),
            subtitle: const Text('Исходящий аудиозвонок • 14:10',
                style: TextStyle(color: Color(0xFF94A3B8))),
            trailing: IconButton(
              icon: const Icon(Icons.call_outlined,
                  color: PochtaColors.orangeStart),
              onPressed: () => onStartCall('Руслан', false),
            ),
          ),
        ],
      ),
    );
  }
}

class ActiveCallScreen extends StatelessWidget {
  final String peerName;
  final List<Color>? avatarGradient;
  final bool isVideo;

  const ActiveCallScreen({
    super.key,
    required this.peerName,
    this.avatarGradient,
    required this.isVideo,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PochtaColors.bgDeepNight,
      body: PochtaAmbientBackground(
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Text('POCHTA E2EE CALL',
                    style: TextStyle(
                        color: PochtaColors.orangeStart,
                        letterSpacing: 1.5,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
              Column(
                children: [
                  PochtaStylizedAvatar(
                    initials: peerName.characters.first,
                    gradientColors: avatarGradient ??
                        const [Color(0xFFEC4899), Color(0xFF831843)],
                    radius: 52,
                  ),
                  const SizedBox(height: 18),
                  Text(peerName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(
                      isVideo ? 'Видеозвонок • Соединение...' : 'Вызов • 00:04',
                      style: const TextStyle(color: Color(0xFF94A3B8))),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFF1E293B),
                      child: Icon(Icons.mic_off_rounded, color: Colors.white),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const CircleAvatar(
                        radius: 32,
                        backgroundColor: Color(0xFFEF4444),
                        child: Icon(Icons.call_end_rounded,
                            color: Colors.white, size: 30),
                      ),
                    ),
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFF1E293B),
                      child: Icon(Icons.volume_up_rounded, color: Colors.white),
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

class ProfileTab extends StatelessWidget {
  final bool isDarkTheme;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onLogout;

  const ProfileTab({
    super.key,
    required this.isDarkTheme,
    required this.onThemeChanged,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Профиль',
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: PochtaColors.glassFillDark,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: PochtaColors.glassBorderDark),
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    const PochtaStylizedAvatar(
                      initials: 'И',
                      gradientColors: [Color(0xFF3B82F6), Color(0xFF1E3A8A)],
                      radius: 32,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: PochtaColors.bgMidnight,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Icon(Icons.camera_alt_outlined,
                            color: Colors.white, size: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ильяс',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.circle,
                              size: 10, color: PochtaColors.onlineGreen),
                          SizedBox(width: 6),
                          Text('Онлайн',
                              style: TextStyle(
                                  color: PochtaColors.onlineGreen,
                                  fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white54),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: PochtaColors.glassFillDark,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: PochtaColors.glassBorderDark),
            ),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.nightlight_round,
                  color: Color(0xFF94A3B8)),
              title: const Text('Тёмная тема',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              activeColor: Colors.white,
              activeTrackColor: PochtaColors.electricBlue,
              value: isDarkTheme,
              onChanged: onThemeChanged,
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            tileColor: PochtaColors.glassFillDark,
            leading: const Icon(Icons.security_rounded,
                color: PochtaColors.orangeStart),
            title: const Text('Секретные чаты и E2EE ключи',
                style: TextStyle(color: Colors.white)),
            subtitle: const Text('X25519 + AES-256-GCM • Устройство защищено',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: onLogout,
            child: const Text('Выйти из аккаунта',
                style: TextStyle(color: Color(0xFFEF4444), fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
