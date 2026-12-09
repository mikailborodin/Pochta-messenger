import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String kSupabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://your-project.supabase.co',
);
const String kSupabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue: 'your-anon-key',
);
const String kEnvelopeGlbAsset = 'assets/models/pochta_envelope.glb';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarBrightness: Brightness.dark),
  );
  runApp(const PochtaReleaseCandidateApp());
}

class PochtaSoundEngine {
  static final AudioPlayer _fxPlayer = AudioPlayer();
  static final Map<String, String> _toneCache = <String, String>{};

  static Future<void> playSend() => _playTone(key: 'send', freq: 740, ms: 90);
  static Future<void> playReceive() =>
      _playTone(key: 'recv', freq: 560, ms: 120);
  static Future<void> playRecordToggle(bool start) => _playTone(
        key: start ? 'rec_on' : 'rec_off',
        freq: start ? 880 : 440,
        ms: 85,
      );

  static Future<void> _playTone({
    required String key,
    required double freq,
    required int ms,
  }) async {
    try {
      String? filePath = _toneCache[key];
      if (filePath == null || !File(filePath).existsSync()) {
        final dir = await getTemporaryDirectory();
        filePath = '${dir.path}/pochta_fx_$key.wav';
        final bytes = _buildSineWav(frequencyHz: freq, durationMs: ms);
        await File(filePath).writeAsBytes(bytes, flush: true);
        _toneCache[key] = filePath;
      }
      await _fxPlayer.stop();
      await _fxPlayer.play(DeviceFileSource(filePath));
    } catch (_) {}
  }

  static Uint8List _buildSineWav({
    required double frequencyHz,
    required int durationMs,
  }) {
    const int sampleRate = 22050;
    final int numSamples = (sampleRate * durationMs / 1000).round();
    final int dataSize = numSamples * 2;
    final ByteData header = ByteData(44);

    header.setUint8(0, 0x52); // R
    header.setUint8(1, 0x49); // I
    header.setUint8(2, 0x46); // F
    header.setUint8(3, 0x46); // F
    header.setUint32(4, 36 + dataSize, Endian.little);
    header.setUint8(8, 0x57); // W
    header.setUint8(9, 0x41); // A
    header.setUint8(10, 0x56); // V
    header.setUint8(11, 0x45); // E
    header.setUint8(12, 0x66); // f
    header.setUint8(13, 0x6D); // m
    header.setUint8(14, 0x74); // t
    header.setUint8(15, 0x20); // ' '
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little);
    header.setUint16(22, 1, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * 2, Endian.little);
    header.setUint16(32, 2, Endian.little);
    header.setUint16(34, 16, Endian.little);
    header.setUint8(36, 0x64); // d
    header.setUint8(37, 0x61); // a
    header.setUint8(38, 0x74); // t
    header.setUint8(39, 0x61); // a
    header.setUint32(40, dataSize, Endian.little);

    final Uint8List pcm = Uint8List(dataSize);
    final ByteData pcmView = ByteData.view(pcm.buffer);

    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      final double envelope = math.sin(math.pi * (i / numSamples));
      final double sample =
          math.sin(2 * math.pi * frequencyHz * t) * envelope * 0.28;
      final int intSample = (sample * 32767).round().clamp(-32768, 32767);
      pcmView.setInt16(i * 2, intSample, Endian.little);
    }

    final BytesBuilder builder = BytesBuilder(copy: false);
    builder.add(header.buffer.asUint8List());
    builder.add(pcm);
    return builder.toBytes();
  }
}

class PochtaCloudApi {
  static bool get isLive =>
      kSupabaseUrl.startsWith('https://') &&
      !kSupabaseUrl.contains('ТВОЙ_ID') &&
      !kSupabaseUrl.contains('your-project') &&
      kSupabaseAnonKey.isNotEmpty &&
      kSupabaseAnonKey != 'your-anon-key';

  static Map<String, String> get _headers => <String, String>{
        'apikey': kSupabaseAnonKey,
        'Authorization': 'Bearer $kSupabaseAnonKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      };

  static Future<List>> loadRoomMessages(
    String roomId,
  ) async {
    if (!isLive) return >[];
    try {
      final uri = Uri.parse(
        '$kSupabaseUrl/rest/v1/messages?room_id=eq.${Uri.encodeComponent(roomId)}&order=id.asc&limit=150',
      );
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is List) {
          return decoded
              .whereType()
              .map((Map item) => Map<String, dynamic>.from(item))
              .toList();
        }
      }
    } catch (_) {}
    return >[];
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
        body: jsonEncode(<String, dynamic>{
          'room_id': roomId,
          'sender_name': senderName,
          'text': text,
          'msg_type': msgType,
        }),
      );
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}

class PochtaReleaseCandidateApp extends StatefulWidget {
  const PochtaReleaseCandidateApp({super.key});

  @override
  State<PochtaReleaseCandidateApp> createState() =>
      _PochtaReleaseCandidateAppState();
}

class _PochtaReleaseCandidateAppState extends State<PochtaReleaseCandidateApp> {
  bool _isDarkTheme = true;
  bool _soundEnabled = true;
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
      _userPhone =
          prefs.getString('pochta_user_phone') ?? '+7 (999) 842-19-03';
      _userAbout = prefs.getString('pochta_user_about') ?? 'На связи в Pochta';
      _avatarIndex = prefs.getInt('pochta_avatar_idx') ?? 0;
      _isDarkTheme = prefs.getBool('pochta_dark_theme') ?? true;
      _soundEnabled = prefs.getBool('pochta_sound_enabled') ?? true;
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

  Future<void> _toggleSound(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pochta_sound_enabled', val);
    setState(() => _soundEnabled = val);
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
      ),
      home: _userName == null
          ? PochtaWelcomeAuthScreen(onAuthorized: _completeAuth)
          : PochtaMainShell(
              isDarkTheme: _isDarkTheme,
              soundEnabled: _soundEnabled,
              onToggleTheme: _toggleTheme,
              onToggleSound: _toggleSound,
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

class LiquidGlassSurface extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final bool isDark;
  final EdgeInsetsGeometry? padding;

  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 24,
    required this.isDark,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final topColor = isDark
        ? const Color(0xFF1A202C).withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.85);
    final bottomColor = isDark
        ? const Color(0xFF10141D).withValues(alpha: 0.68)
        : Colors.white.withValues(alpha: 0.65);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[topColor, bottomColor],
            ),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.16)
                  : Colors.white.withValues(alpha: 0.9),
              width: 1.1,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.38 : 0.08),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class Pochta3DEnvelopeStage extends StatefulWidget {
  final double size;
  final int badgeCount;

  const Pochta3DEnvelopeStage({
    super.key,
    required this.size,
    this.badgeCount = 0,
  });

  @override
  State<Pochta3DEnvelopeStage> createState() => _Pochta3DEnvelopeStageState();
}

class _Pochta3DEnvelopeStageState extends State<Pochta3DEnvelopeStage>
    with SingleTickerProviderStateMixin {
  bool _hasGlbModel = false;
  late final AnimationController _floatCtrl;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
    _checkGlbAsset();
  }

  Future<void> _checkGlbAsset() async {
    try {
      await rootBundle.load(kEnvelopeGlbAsset);
      if (mounted) {
        setState(() => _hasGlbModel = true);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _hasGlbModel = false);
      }
    }
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasGlbModel) {
      return SizedBox(
        width: widget.size * 1.35,
        height: widget.size * 1.15,
        child: const ModelViewer(
          src: kEnvelopeGlbAsset,
          alt: 'Pochta 3D Envelope',
          autoRotate: true,
          cameraControls: true,
          backgroundColor: Colors.transparent,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _floatCtrl,
      builder: (_, __) {
        final dy = (_floatCtrl.value - 0.5) * 8;
        final tilt = (_floatCtrl.value - 0.5) * 0.05;
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: tilt,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Container(
                  width: widget.size,
                  height: widget.size * 0.76,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.size * 0.18),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[Color(0xFFFFFFFF), Color(0xFFD1D5DB)],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.75),
                      width: 1.2,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: const Color(0xFFFF9500).withValues(alpha: 0.28),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.55),
                        blurRadius: 24,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(widget.size * 0.18),
                    child: CustomPaint(painter: _Envelope3DGlossPainter()),
                  ),
                ),
                if (widget.badgeCount > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${widget.badgeCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Envelope3DGlossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bottomFold = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color(0xFFE5E7EB), Color(0xFFCBD5E1)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final bottomPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.5, size.height * 0.44)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(bottomPath, bottomFold);

    final flapPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color(0xFFFFC233), Color(0xFFFF8500)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.62));

    final flapPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.5, size.height * 0.54)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(flapPath, flapPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PochtaWelcomeAuthScreen extends StatefulWidget {
  final Function(String name, String phone) onAuthorized;
  const PochtaWelcomeAuthScreen({super.key, required this.onAuthorized});

  @override
  State<PochtaWelcomeAuthScreen> createState() =>
      _PochtaWelcomeAuthScreenState();
}

class _PochtaWelcomeAuthScreenState extends State<PochtaWelcomeAuthScreen>
    with SingleTickerProviderStateMixin {
  bool _showInputs = false;
  final _nameController = TextEditingController(text: 'Ильяс');
  final _phoneController = TextEditingController(text: '+7 (999) 842-19-03');
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090C12),
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _waveCtrl,
              builder: (_, __) => CustomPaint(
                painter: _WelcomeWavesPainter(phase: _waveCtrl.value),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Column(
                children: <Widget>[
                  const Spacer(flex: 3),
                  const Pochta3DEnvelopeStage(size: 118, badgeCount: 1),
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
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: _showInputs
                        ? Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: LiquidGlassSurface(
                              isDark: true,
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: <Widget>[
                                  TextField(
                                    controller: _nameController,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                      labelText: 'Ваше имя',
                                      labelStyle:
                                          TextStyle(color: Colors.white70),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                      labelText: 'Номер телефона',
                                      labelStyle:
                                          TextStyle(color: Colors.white70),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9500),
                        elevation: 12,
                        shadowColor:
                            const Color(0xFFFF9500).withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(27),
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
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
                        padding:
                            EdgeInsets.symmetric(vertical: 6, horizontal: 20),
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
  final double phase;
  _WelcomeWavesPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final shift = (phase - 0.5) * 24;

    final topBlue = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          const Color(0xFF1D4ED8).withValues(alpha: 0.42),
          const Color(0xFF090C12).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.55));

    final topPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.35 + shift * 0.4)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.48 - shift * 0.3,
          0, size.height * 0.28)
      ..close();
    canvas.drawPath(topPath, topBlue);

    final wavePaint = Paint()
      ..shader = LinearGradient(
        colors: <Color>[
          const Color(0xFF1E3A8A).withValues(alpha: 0.35),
          const Color(0xFFFF8A00).withValues(alpha: 0.82),
          const Color(0xFFFF6B00).withValues(alpha: 0.92),
        ],
      ).createShader(
        Rect.fromLTWH(0, size.height * 0.52, size.width, size.height * 0.26),
      );

    final wavePath = Path()
      ..moveTo(0, size.height * 0.66 + shift * 0.5)
      ..cubicTo(
          size.width * 0.32,
          size.height * 0.54 - shift * 0.4,
          size.width * 0.68,
          size.height * 0.72 + shift * 0.4,
          size.width,
          size.height * 0.56 - shift * 0.3)
      ..lineTo(size.width, size.height * 0.72)
      ..cubicTo(size.width * 0.65, size.height * 0.80, size.width * 0.30,
          size.height * 0.65, 0, size.height * 0.74)
      ..close();
    canvas.drawPath(wavePath, wavePaint);
  }

  @override
  bool shouldRepaint(covariant _WelcomeWavesPainter oldDelegate) =>
      oldDelegate.phase != phase;
}

enum MsgKind { text, stickerHeart, voice, photo }

class PochtaMessage {
  final String sender;
  final String text;
  final String time;
  final bool isMe;
  final MsgKind kind;
  final String? duration;
  final String? audioPath;

  PochtaMessage({
    required this.sender,
    required this.text,
    required this.time,
    required this.isMe,
    this.kind = MsgKind.text,
    this.duration,
    this.audioPath,
  });
}

class StoryItem {
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final bool isAddStory;
  final bool hasRing;

  const StoryItem({
    required this.title,
    required this.subtitle,
    required this.gradient,
    this.isAddStory = false,
    this.hasRing = true,
  });
}

class PochtaRoom {
  final String roomId;
  final String title;
  final String phone;
  final String subtitle;
  final bool isOnline;
  final bool isGroup;
  final bool blankAvatar;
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
    this.blankAvatar = false,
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

class PochtaMainShell extends StatefulWidget {
  final bool isDarkTheme;
  final bool soundEnabled;
  final ValueChanged<bool> onToggleTheme;
  final ValueChanged<bool> onToggleSound;
  final String userName;
  final String userPhone;
  final String userAbout;
  final int avatarIndex;
  final Function({String? name, String? about, int? avatar}) onUpdateProfile;
  final VoidCallback onLogout;

  const PochtaMainShell({
    super.key,
    required this.isDarkTheme,
    required this.soundEnabled,
    required this.onToggleTheme,
    required this.onToggleSound,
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
  late List<StoryItem> _stories;

  @override
  void initState() {
    super.initState();
    _stories = <StoryItem>[
      const StoryItem(
        title: 'Истории',
        subtitle: 'Добавить свою историю в Pochta',
        gradient: <Color>[Color(0xFF374151), Color(0xFF1F2937)],
        isAddStory: true,
        hasRing: false,
      ),
      const StoryItem(
        title: 'Алина',
        subtitle: 'Вечерняя прогулка и кофе ☕',
        gradient: <Color>[Color(0xFFEC4899), Color(0xFFFF9500)],
      ),
      const StoryItem(
        title: 'Руслан',
        subtitle: 'Готовим релиз iOS без сбоев 🔥',
        gradient: <Color>[Color(0xFF2563EB), Color(0xFF06B6D4)],
      ),
      const StoryItem(
        title: 'Мадина',
        subtitle: 'Новые фото в ленте ✨',
        gradient: <Color>[Color(0xFF8B5CF6), Color(0xFFEC4899)],
      ),
      const StoryItem(
        title: 'Артур',
        subtitle: 'Увидимся вечером в центре',
        gradient: <Color>[Color(0xFF10B981), Color(0xFF3B82F6)],
      ),
    ];

    _rooms = <PochtaRoom>[
      PochtaRoom(
        roomId: 'alina_chat',
        title: 'Алина ❤️',
        phone: '+7 (916) 540-11-22',
        subtitle: 'Онлайн',
        isOnline: true,
        isPinned: true,
        unread: 2,
        colors: const <Color>[Color(0xFFEC4899), Color(0xFFFF9500)],
        storyText: 'На связи в Pochta ✨',
        demoMessages: <PochtaMessage>[
          PochtaMessage(
            sender: 'Алина ❤️',
            text: 'Я скучаю по тебе...',
            time: '21:40',
            isMe: false,
          ),
          PochtaMessage(
            sender: 'Я',
            text: 'Я тоже ❤️',
            time: '21:42',
            isMe: true,
          ),
          PochtaMessage(
            sender: 'Алина ❤️',
            text: 'Скоро увидимся?',
            time: '21:43',
            isMe: false,
          ),
          PochtaMessage(
            sender: 'Алина ❤️',
            text: 'Голосовое сообщение',
            time: '21:44',
            isMe: false,
            kind: MsgKind.voice,
            duration: '0:12',
          ),
          PochtaMessage(
            sender: 'Я',
            text: 'Обязательно',
            time: '21:45',
            isMe: true,
          ),
          PochtaMessage(
            sender: 'Алина ❤️',
            text: '💌',
            time: '21:46',
            isMe: false,
            kind: MsgKind.stickerHeart,
          ),
        ],
      ),
      PochtaRoom(
        roomId: 'ruslan_chat',
        title: 'Руслан',
        phone: '+7 (925) 310-88-44',
        subtitle: 'Онлайн',
        isOnline: true,
        unread: 1,
        colors: const <Color>[Color(0xFF2563EB), Color(0xFF06B6D4)],
        storyText: 'Тренировка закончена',
        demoMessages: <PochtaMessage>[
          PochtaMessage(
            sender: 'Руслан',
            text: 'Отлично, брат!',
            time: '20:32',
            isMe: false,
          ),
        ],
      ),
      PochtaRoom(
        roomId: 'madina_chat',
        title: 'Мадина',
        phone: '+7 (903) 712-45-90',
        subtitle: 'Была недавно',
        isOnline: false,
        colors: const <Color>[Color(0xFF8B5CF6), Color(0xFFEC4899)],
        storyText: 'На связи',
        demoMessages: <PochtaMessage>[
          PochtaMessage(
            sender: 'Мадина',
            text: 'Хорошо, спасибо!',
            time: '18:18',
            isMe: false,
          ),
        ],
      ),
      PochtaRoom(
        roomId: 'artur_chat',
        title: 'Артур',
        phone: '+7 (985) 204-61-19',
        subtitle: 'Онлайн',
        isOnline: true,
        colors: const <Color>[Color(0xFF10B981), Color(0xFF3B82F6)],
        storyText: 'На связи',
        demoMessages: <PochtaMessage>[
          PochtaMessage(
            sender: 'Артур',
            text: 'Давай встретимся?',
            time: '17:50',
            isMe: false,
          ),
        ],
      ),
      PochtaRoom(
        roomId: 'family_chat',
        title: 'Семья',
        phone: 'Групповой чат • 4 участника',
        subtitle: 'Вы, Алина, Руслан, Мадина',
        isOnline: true,
        isGroup: true,
        isMuted: true,
        colors: const <Color>[Color(0xFFF59E0B), Color(0xFFEF4444)],
        storyText: 'Семейные выходные',
        demoMessages: <PochtaMessage>[
          PochtaMessage(
            sender: 'Семья',
            text: 'Фото',
            time: '16:27',
            isMe: false,
            kind: MsgKind.photo,
          ),
        ],
      ),
    ];

    _calls = <CallHistoryItem>[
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
          soundEnabled: widget.soundEnabled,
          onChanged: () => setState(() {}),
          onLogCall: (bool isVideo) {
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

  void _openStory(StoryItem story) {
    if (story.isAddStory) {
      final ctrl = TextEditingController();
      showCupertinoDialog(
        context: context,
        builder: (_) => CupertinoAlertDialog(
          title: const Text('Новая история'),
          content: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: CupertinoTextField(
              controller: ctrl,
              placeholder: 'Что нового?',
            ),
          ),
          actions: <Widget>[
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () {
                final text = ctrl.text.trim();
                Navigator.pop(context);
                if (text.isNotEmpty) {
                  setState(() {
                    _stories.insert(
                      1,
                      StoryItem(
                        title: widget.userName,
                        subtitle: text,
                        gradient: const <Color>[
                          Color(0xFFFF9500),
                          Color(0xFFEF4444),
                        ],
                      ),
                    );
                  });
                }
              },
              child: const Text('Опубликовать'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: LiquidGlassSurface(
          isDark: true,
          borderRadius: 28,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: story.gradient),
                ),
                alignment: Alignment.center,
                child: Text(
                  story.title.characters.first,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                story.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                story.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9500),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Закрыть',
                    style: TextStyle(
                      color: Color(0xFF111827),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final bg = isDark ? const Color(0xFF0A0D14) : const Color(0xFFF3F4F6);

    final pages = <Widget>[
      ChatsTabView(
        rooms: _rooms,
        stories: _stories,
        isDarkTheme: isDark,
        onOpenRoom: _openRoom,
        onOpenStory: _openStory,
        onTogglePin: (PochtaRoom r) => setState(() => r.isPinned = !r.isPinned),
        onToggleMute: (PochtaRoom r) => setState(() => r.isMuted = !r.isMuted),
        onDelete: (PochtaRoom r) => setState(() => _rooms.remove(r)),
      ),
      ContactsTabView(
        rooms: _rooms,
        isDarkTheme: isDark,
        onOpenRoom: _openRoom,
        onAddContact: (String name, String phone) {
          final created = PochtaRoom(
            roomId: 'room_${DateTime.now().millisecondsSinceEpoch}',
            title: name,
            phone: phone,
            subtitle: 'Онлайн',
            isOnline: true,
            colors: const <Color>[Color(0xFFFF9500), Color(0xFFEF4444)],
            storyText: 'На связи в Pochta',
            demoMessages: <PochtaMessage>[
              PochtaMessage(
                sender: widget.userName,
                text: 'Привет! Теперь мы на связи в Pochta.',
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
        soundEnabled: widget.soundEnabled,
        onToggleTheme: widget.onToggleTheme,
        onToggleSound: widget.onToggleSound,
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
          child: LiquidGlassSurface(
            isDark: isDark,
            borderRadius: 32,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: SizedBox(
              height: 54,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: <Widget>[
                  _navItem(
                    0,
                    CupertinoIcons.chat_bubble_fill,
                    CupertinoIcons.chat_bubble,
                    'Чаты',
                    badge: _rooms.fold<int>(
                        0, (int s, PochtaRoom r) => s + r.unread),
                  ),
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
    );
  }

  Widget _navItem(
    int index,
    IconData activeIcon,
    IconData idleIcon,
    String label, {
    int badge = 0,
  }) {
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
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: active
                ? (widget.isDarkTheme
                    ? Colors.white.withValues(alpha: 0.12)
                    : orange.withValues(alpha: 0.16))
                : Colors.transparent,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Icon(
                    active ? activeIcon : idleIcon,
                    color: active ? orange : idleColor,
                    size: 22,
                  ),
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

class ChatsTabView extends StatefulWidget {
  final List<PochtaRoom> rooms;
  final List<StoryItem> stories;
  final bool isDarkTheme;
  final ValueChanged<PochtaRoom> onOpenRoom;
  final ValueChanged<StoryItem> onOpenStory;
  final ValueChanged<PochtaRoom> onTogglePin;
  final ValueChanged<PochtaRoom> onToggleMute;
  final ValueChanged<PochtaRoom> onDelete;

  const ChatsTabView({
    super.key,
    required this.rooms,
    required this.stories,
    required this.isDarkTheme,
    required this.onOpenRoom,
    required this.onOpenStory,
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

  void _showActions(PochtaRoom room) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => CupertinoActionSheet(
        title: Text(room.title),
        actions: <Widget>[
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

    final sorted = <PochtaRoom>[...widget.rooms]
      ..sort(
        (PochtaRoom a, PochtaRoom b) =>
            (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0),
      );

    final filtered = sorted.where((PochtaRoom r) {
      if (!r.title.toLowerCase().contains(_search.toLowerCase())) return false;
      if (_filter == 1) return !r.isGroup;
      if (_filter == 2) return r.isGroup;
      if (_filter == 3) return r.unread > 0;
      return true;
    }).toList();

    const filterTitles = <String>['Все', 'Личные', 'Группы', 'Непрочитанные'];

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Чаты',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                IconButton(
                  icon: const Icon(CupertinoIcons.square_pencil,
                      color: Color(0xFFFF9500), size: 24),
                  onPressed: () {
                    if (widget.rooms.isNotEmpty) {
                      widget.onOpenRoom(widget.rooms.first);
                    }
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: searchBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                onChanged: (String v) => setState(() => _search = v),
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
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filterTitles.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int idx) {
                final sel = _filter == idx;
                return GestureDetector(
                  onTap: () => setState(() => _filter = idx),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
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
          SizedBox(
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: widget.stories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (BuildContext context, int idx) {
                final s = widget.stories[idx];
                return GestureDetector(
                  onTap: () => widget.onOpenStory(s),
                  child: SizedBox(
                    width: 60,
                    child: Column(
                      children: <Widget>[
                        Container(
                          width: 56,
                          height: 56,
                          padding: const EdgeInsets.all(2.2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: s.hasRing
                                ? const LinearGradient(
                                    colors: <Color>[
                                      Color(0xFFFF9500),
                                      Color(0xFFEC4899),
                                      Color(0xFF3B82F6),
                                    ],
                                  )
                                : null,
                            border: s.hasRing
                                ? null
                                : Border.all(
                                    color: isDark
                                        ? Colors.white24
                                        : Colors.black26,
                                  ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(colors: s.gradient),
                            ),
                            alignment: Alignment.center,
                            child: s.isAddStory
                                ? const Icon(CupertinoIcons.plus,
                                    color: Colors.white, size: 22)
                                : Text(
                                    s.title.characters.first,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          s.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: subColor),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Divider(height: 1, color: isDark ? Colors.white10 : Colors.black12),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 100),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 78,
                color: isDark ? Colors.white10 : Colors.black12,
              ),
              itemBuilder: (BuildContext context, int idx) {
                final room = filtered[idx];
                final last = room.demoMessages.last;
                final preview = last.kind == MsgKind.stickerHeart
                    ? '💌 Стикер Pochta'
                    : (last.kind == MsgKind.photo
                        ? 'Фото'
                        : (last.kind == MsgKind.voice
                            ? 'Голосовое (${last.duration ?? '0:05'})'
                            : last.text));

                return InkWell(
                  onTap: () => widget.onOpenRoom(room),
                  onLongPress: () => _showActions(room),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 11),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: room.blankAvatar
                                ? const Color(0xFF2A2F3A)
                                : null,
                            gradient: room.blankAvatar
                                ? null
                                : LinearGradient(colors: room.colors),
                          ),
                          alignment: Alignment.center,
                          child: room.blankAvatar
                              ? null
                              : Text(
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
                            children: <Widget>[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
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
                                children: <Widget>[
                                  if (last.isMe) ...<Widget>[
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
}

class PochtaChatScreen extends StatefulWidget {
  final PochtaRoom room;
  final String myName;
  final bool isDarkTheme;
  final bool soundEnabled;
  final VoidCallback onChanged;
  final ValueChanged<bool> onLogCall;

  const PochtaChatScreen({
    super.key,
    required this.room,
    required this.myName,
    required this.isDarkTheme,
    required this.soundEnabled,
    required this.onChanged,
    required this.onLogCall,
  });

  @override
  State<PochtaChatScreen> createState() => _PochtaChatScreenState();
}

class _PochtaChatScreenState extends State<PochtaChatScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  Timer? _syncTimer;
  Timer? _recordTimer;
  bool _typing = false;
  bool _isRecording = false;
  int _recordSeconds = 0;

  @override
  void initState() {
    super.initState();
    if (PochtaCloudApi.isLive) {
      _pullRemoteMessages();
      _syncTimer = Timer.periodic(
          const Duration(seconds: 2), (_) => _pullRemoteMessages());
    }
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _recordTimer?.cancel();
    _recorder.dispose();
    _player.dispose();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  String _nowTime() {
    final t = TimeOfDay.now();
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(int totalSeconds) {
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '$mins:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _toggleVoiceRecording() async {
    if (_isRecording) {
      _recordTimer?.cancel();
      if (widget.soundEnabled) {
        await PochtaSoundEngine.playRecordToggle(false);
      }
      final path = await _recorder.stop();
      final dur = _formatDuration(_recordSeconds < 1 ? 1 : _recordSeconds);
      setState(() {
        _isRecording = false;
        _recordSeconds = 0;
      });
      if (path != null && path.isNotEmpty) {
        await _send(
          kind: MsgKind.voice,
          overrideText: 'Голосовое сообщение',
          duration: dur,
          audioPath: path,
        );
      }
      return;
    }

    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) return;

      final dir = await getTemporaryDirectory();
      final filePath =
          '${dir.path}/pochta_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: filePath,
      );

      HapticFeedback.mediumImpact();
      if (widget.soundEnabled) {
        await PochtaSoundEngine.playRecordToggle(true);
      }
      setState(() {
        _isRecording = true;
        _recordSeconds = 0;
      });

      _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(() => _recordSeconds += 1);
        }
      });
    } catch (_) {
      setState(() => _isRecording = false);
    }
  }

  Future<void> _pullRemoteMessages() async {
    final rows = await PochtaCloudApi.loadRoomMessages(widget.room.roomId);
    if (!mounted || rows.isEmpty) return;

    setState(() {
      widget.room.demoMessages
        ..clear()
        ..addAll(rows.map((Map<String, dynamic> r) {
          final sender = (r['sender_name'] ?? 'Гость').toString();
          final type = (r['msg_type'] ?? 'text').toString();
          return PochtaMessage(
            sender: sender,
            text: (r['text'] ?? '').toString(),
            time: _nowTime(),
            isMe: sender == widget.myName,
            kind: type == 'sticker' ? MsgKind.stickerHeart : MsgKind.text,
          );
        }));
    });
    widget.onChanged();
  }

  Future<void> _send({
    MsgKind kind = MsgKind.text,
    String? overrideText,
    String? duration,
    String? audioPath,
  }) async {
    final txt = (overrideText ?? _inputCtrl.text).trim();
    if (kind == MsgKind.text && txt.isEmpty) return;
    if (kind == MsgKind.text) _inputCtrl.clear();

    HapticFeedback.lightImpact();
    if (widget.soundEnabled) {
      await PochtaSoundEngine.playSend();
    }

    setState(() {
      widget.room.demoMessages.add(
        PochtaMessage(
          sender: widget.myName,
          text: txt,
          time: _nowTime(),
          isMe: true,
          kind: kind,
          duration: duration,
          audioPath: audioPath,
        ),
      );
    });
    widget.onChanged();
    _scrollBottom();

    if (PochtaCloudApi.isLive && kind != MsgKind.voice) {
      await PochtaCloudApi.pushMessage(
        roomId: widget.room.roomId,
        senderName: widget.myName,
        text: txt,
        msgType: kind == MsgKind.stickerHeart ? 'sticker' : 'text',
      );
      await _pullRemoteMessages();
    } else if (kind != MsgKind.voice) {
      setState(() => _typing = true);
      Future.delayed(const Duration(milliseconds: 1100), () async {
        if (!mounted) return;
        if (widget.soundEnabled) {
          await PochtaSoundEngine.playReceive();
        }
        setState(() {
          _typing = false;
          widget.room.demoMessages.add(
            PochtaMessage(
              sender: widget.room.title,
              text: 'Принято в Pochta!',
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 140,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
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
      backgroundColor:
          isDark ? const Color(0xFF0E121A) : const Color(0xFFEAECEF),
      appBar: AppBar(
        backgroundColor: barBg,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(CupertinoIcons.back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: widget.room.blankAvatar
                    ? const Color(0xFF2A2F3A)
                    : widget.room.colors.first,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: widget.room.blankAvatar
                  ? null
                  : Text(
                      widget.room.title.characters.first,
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
                children: <Widget>[
                  Text(
                    widget.room.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  Text(
                    _isRecording
                        ? 'Запись голосового: ${_formatDuration(_recordSeconds)}'
                        : (_typing ? 'печатает...' : widget.room.subtitle),
                    style: TextStyle(
                      fontSize: 12,
                      color: (_typing || _isRecording)
                          ? const Color(0xFFFF9500)
                          : const Color(0xFF22C55E),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(CupertinoIcons.phone,
                color: Color(0xFFFF9500), size: 22),
            onPressed: () => widget.onLogCall(false),
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.video_camera,
                color: Color(0xFFFF9500), size: 27),
            onPressed: () => widget.onLogCall(true),
          ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          Positioned.fill(
              child: CustomPaint(painter: _WallpaperPainter(isDark: isDark))),
          Column(
            children: <Widget>[
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  itemCount: widget.room.demoMessages.length,
                  itemBuilder: (BuildContext context, int idx) {
                    final m = widget.room.demoMessages[idx];
                    final isLatest = idx == widget.room.demoMessages.length - 1;

                    Widget bubble;
                    if (m.kind == MsgKind.stickerHeart) {
                      bubble = Align(
                        alignment: m.isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: const Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          child: HeartEnvelopeSticker3D(),
                        ),
                      );
                    } else if (m.kind == MsgKind.voice) {
                      bubble = Align(
                        alignment: m.isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: _VoiceMessageBubble(
                          player: _player,
                          audioPath: m.audioPath,
                          duration: m.duration ?? '0:12',
                          time: m.time,
                          isMe: m.isMe,
                          isDark: isDark,
                        ),
                      );
                    } else {
                      bubble = Align(
                        alignment:
                            m.isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 9),
                          constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.78),
                          decoration: BoxDecoration(
                            color: m.isMe ? const Color(0xFFFF9500) : inBubble,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(m.isMe ? 18 : 4),
                              bottomRight: Radius.circular(m.isMe ? 4 : 18),
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  m.text,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    color: m.isMe ? Colors.white : textColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                m.time,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: m.isMe
                                      ? Colors.white.withValues(alpha: 0.85)
                                      : subColor,
                                ),
                              ),
                              if (m.isMe) ...<Widget>[
                                const SizedBox(width: 3),
                                const Icon(Icons.done_all,
                                    size: 15, color: Colors.white),
                              ],
                            ],
                          ),
                        ),
                      );
                    }

                    if (!isLatest) return bubble;

                    return TweenAnimationBuilder<double>(
                      key: ValueKey<int>(widget.room.demoMessages.length),
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      builder: (_, double v, Widget? child) {
                        return Opacity(
                          opacity: v,
                          child: Transform.translate(
                            offset: Offset(0, (1 - v) * 12),
                            child: child,
                          ),
                        );
                      },
                      child: bubble,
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
                    children: <Widget>[
                      IconButton(
                        icon: Icon(
                          _isRecording
                              ? CupertinoIcons.stop_circle_fill
                              : CupertinoIcons.mic,
                          color: _isRecording
                              ? const Color(0xFFEF4444)
                              : subColor,
                          size: 23,
                        ),
                        onPressed: _toggleVoiceRecording,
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
                            children: <Widget>[
                              Expanded(
                                child: TextField(
                                  controller: _inputCtrl,
                                  style:
                                      TextStyle(color: textColor, fontSize: 15),
                                  decoration: InputDecoration(
                                    hintText: _isRecording
                                        ? 'Идёт запись...'
                                        : 'Сообщение...',
                                    hintStyle: TextStyle(color: subColor),
                                    border: InputBorder.none,
                                  ),
                                  onSubmitted: (_) => _send(),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _send(
                                  kind: MsgKind.stickerHeart,
                                  overrideText: '💌',
                                ),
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
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF9500),
                            shape: BoxShape.circle,
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: const Color(0xFFFF9500)
                                    .withValues(alpha: 0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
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
}

class _VoiceMessageBubble extends StatefulWidget {
  final AudioPlayer player;
  final String? audioPath;
  final String duration;
  final String time;
  final bool isMe;
  final bool isDark;

  const _VoiceMessageBubble({
    required this.player,
    required this.audioPath,
    required this.duration,
    required this.time,
    required this.isMe,
    required this.isDark,
  });

  @override
  State<_VoiceMessageBubble> createState() => _VoiceMessageBubbleState();
}

class _VoiceMessageBubbleState extends State<_VoiceMessageBubble> {
  bool _playing = false;
  Timer? _playTimer;
  double _progress = 0.0;

  @override
  void dispose() {
    _playTimer?.cancel();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_playing) {
      _playTimer?.cancel();
      try {
        await widget.player.pause();
      } catch (_) {}
      setState(() => _playing = false);
      return;
    }

    setState(() {
      _playing = true;
      if (_progress >= 1.0) _progress = 0.0;
    });

    final hasRealFile =
        widget.audioPath != null && File(widget.audioPath!).existsSync();
    if (hasRealFile) {
      try {
        await widget.player.stop();
        await widget.player.play(DeviceFileSource(widget.audioPath!));
      } catch (_) {}
    }

    _playTimer = Timer.periodic(const Duration(milliseconds: 120), (Timer t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _progress += 0.03;
        if (_progress >= 1.0) {
          _progress = 1.0;
          _playing = false;
          t.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    const heights = <double>[
      8, 16, 12, 22, 14, 24, 10, 18, 25, 13, 19, 11, 22, 15, 9, 17, 21, 10,
    ];
    final bgColor = widget.isMe
        ? const Color(0xFFFF9500)
        : (widget.isDark ? const Color(0xFF222630) : Colors.white);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.72,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          GestureDetector(
            onTap: _togglePlay,
            child: Icon(
              _playing ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Row(
            children: List<Widget>.generate(heights.length, (int i) {
              final active = (i / heights.length) <= _progress;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                width: 3,
                height: heights[i],
                decoration: BoxDecoration(
                  color: active ? Colors.white : Colors.white54,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
          const SizedBox(width: 10),
          Text(
            widget.duration,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class HeartEnvelopeSticker3D extends StatefulWidget {
  const HeartEnvelopeSticker3D({super.key});

  @override
  State<HeartEnvelopeSticker3D> createState() => _HeartEnvelopeSticker3DState();
}

class _HeartEnvelopeSticker3DState extends State<HeartEnvelopeSticker3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (_, __) {
        final scale = 1.0 + (_pulseCtrl.value - 0.5) * 0.06;
        return Transform.scale(
          scale: scale,
          child: SizedBox(
            width: 150,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                const Positioned(
                  left: 6,
                  top: 26,
                  child: Icon(CupertinoIcons.heart,
                      color: Colors.white70, size: 16),
                ),
                const Positioned(
                  right: 8,
                  top: 12,
                  child: Icon(CupertinoIcons.heart_fill,
                      color: Color(0xFFEF4444), size: 18),
                ),
                Transform.rotate(
                  angle: -0.14,
                  child: Container(
                    width: 104,
                    height: 74,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[Color(0xFFFFFFFF), Color(0xFFE5E7EB)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: const Color(0xFF111827), width: 2.5),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.25),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(CupertinoIcons.heart_fill,
                          color: Color(0xFFEF4444), size: 32),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
          ? Colors.white.withValues(alpha: 0.03)
          : Colors.black.withValues(alpha: 0.04)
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
    final subColor =
        isDarkTheme ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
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
                          children: <Widget>[
                            const SizedBox(height: 10),
                            CupertinoTextField(
                                controller: n, placeholder: 'Имя'),
                            const SizedBox(height: 8),
                            CupertinoTextField(
                                controller: p, placeholder: 'Телефон'),
                          ],
                        ),
                        actions: <Widget>[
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
              itemBuilder: (BuildContext context, int idx) {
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

class CallsTabView extends StatelessWidget {
  final List<CallHistoryItem> calls;
  final bool isDarkTheme;

  const CallsTabView(
      {super.key, required this.calls, required this.isDarkTheme});

  @override
  Widget build(BuildContext context) {
    final textColor = isDarkTheme ? Colors.white : const Color(0xFF111827);
    final subColor =
        isDarkTheme ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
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
              itemBuilder: (BuildContext context, int idx) {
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
                    item.isVideo
                        ? CupertinoIcons.video_camera
                        : CupertinoIcons.phone,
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

class ProfileSettingsTabView extends StatefulWidget {
  final bool isDarkTheme;
  final bool soundEnabled;
  final ValueChanged<bool> onToggleTheme;
  final ValueChanged<bool> onToggleSound;
  final String userName;
  final String userPhone;
  final String userAbout;
  final int avatarIndex;
  final Function({String? name, String? about, int? avatar}) onUpdateProfile;
  final VoidCallback onLogout;

  const ProfileSettingsTabView({
    super.key,
    required this.isDarkTheme,
    required this.soundEnabled,
    required this.onToggleTheme,
    required this.onToggleSound,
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
  final List<Color> _avatarColors = const <Color>[
    Color(0xFF2563EB),
    Color(0xFFFF9500),
    Color(0xFF10B981),
  ];

  void _openEditProfile() {
    final nameCtrl = TextEditingController(text: widget.userName);
    final aboutCtrl = TextEditingController(text: widget.userAbout);
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Редактировать профиль'),
        content: Column(
          children: <Widget>[
            const SizedBox(height: 10),
            CupertinoTextField(controller: nameCtrl, placeholder: 'Имя'),
            const SizedBox(height: 8),
            CupertinoTextField(controller: aboutCtrl, placeholder: 'О себе'),
          ],
        ),
        actions: <Widget>[
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              widget.onUpdateProfile(
                name: nameCtrl.text.trim(),
                about: aboutCtrl.text.trim(),
              );
              Navigator.pop(context);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _openInfoSheet(String title, String body) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(title),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(body),
        ),
        actions: <Widget>[
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        children: <Widget>[
          Text('Профиль',
              style: TextStyle(
                  fontSize: 32, fontWeight: FontWeight.w700, color: textColor)),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _openEditProfile,
            child: LiquidGlassSurface(
              isDark: isDark,
              borderRadius: 22,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  GestureDetector(
                    onTap: () => widget.onUpdateProfile(
                        avatar:
                            (widget.avatarIndex + 1) % _avatarColors.length),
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
                      children: <Widget>[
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
                  Icon(CupertinoIcons.chevron_right, color: subColor, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          LiquidGlassSurface(
            isDark: isDark,
            borderRadius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(CupertinoIcons.moon_fill,
                        color: Color(0xFFFF9500)),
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
                Divider(
                    height: 12,
                    color: isDark ? Colors.white12 : Colors.black12),
                Row(
                  children: <Widget>[
                    const Icon(CupertinoIcons.speaker_2_fill,
                        color: Color(0xFFFF9500)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text('Звуки сообщений',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: textColor))),
                    CupertinoSwitch(
                      value: widget.soundEnabled,
                      activeTrackColor: const Color(0xFFFF9500),
                      onChanged: widget.onToggleSound,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LiquidGlassSurface(
            isDark: isDark,
            borderRadius: 22,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: <Widget>[
                _menuRow(
                  icon: CupertinoIcons.person_crop_circle,
                  title: 'Аккаунт',
                  textColor: textColor,
                  subColor: subColor,
                  onTap: _openEditProfile,
                ),
                _menuRow(
                  icon: CupertinoIcons.lock_shield,
                  title: 'Конфиденциальность',
                  textColor: textColor,
                  subColor: subColor,
                  onTap: () => _openInfoSheet(
                    'Конфиденциальность',
                    'Локальное хранение данных в устройстве и синхронизация через Pochta.',
                  ),
                ),
                _menuRow(
                  icon: CupertinoIcons.bell,
                  title: 'Уведомления',
                  textColor: textColor,
                  subColor: subColor,
                  onTap: () => _openInfoSheet(
                    'Уведомления',
                    'Звуковые сигналы и счётчики непрочитанных сообщений настраиваются в профиле.',
                  ),
                ),
                _menuRow(
                  icon: CupertinoIcons.folder,
                  title: 'Данные и память',
                  textColor: textColor,
                  subColor: subColor,
                  onTap: () => _openInfoSheet(
                    'Данные и память',
                    'Кэш сообщений, голосовых записей и звуковых эффектов хранится локально.',
                  ),
                ),
                _menuRow(
                  icon: CupertinoIcons.device_phone_portrait,
                  title: 'Связанные устройства',
                  textColor: textColor,
                  subColor: subColor,
                  onTap: () => _openInfoSheet(
                    'Связанные устройства',
                    'Активный сеанс: iPhone (Pochta 1.0).',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: widget.onLogout,
            child: LiquidGlassSurface(
              isDark: isDark,
              borderRadius: 20,
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: const Center(
                child: Text('Выйти из аккаунта',
                    style: TextStyle(
                        color: Color(0xFFEF4444),
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuRow({
    required IconData icon,
    required String title,
    required Color textColor,
    required Color subColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: subColor, size: 22),
      title: Text(title,
          style: TextStyle(
              color: textColor, fontSize: 15.5, fontWeight: FontWeight.w500)),
      trailing: Icon(CupertinoIcons.chevron_right, color: subColor, size: 17),
    );
  }
}
