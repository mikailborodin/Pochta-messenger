part of 'main.dart';

class Pattern extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0x35685693);
    for (int y = 0; y * 62 < size.height + 50; y++) {
      for (int x = 0; x * 65 < size.width + 50; x++) {
        canvas.save();
        canvas.translate(x * 65.0 + (y.isOdd ? 32 : 0), y * 62.0 + 12);
        canvas.rotate((x * 5 + y * 3) % 9 * .22 - .88);
        switch ((x + 3 * y) % 5) {
          case 0:
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                const Rect.fromLTWH(-15, -10, 30, 20),
                const Radius.circular(4),
              ),
              pen,
            );
            canvas.drawPath(
              Path()
                ..moveTo(-14, -8)
                ..lineTo(0, 2)
                ..lineTo(14, -8),
              pen,
            );
          case 1:
            canvas.drawPath(
              Path()
                ..moveTo(0, 14)
                ..cubicTo(-32, -6, -10, -20, 0, -8)
                ..cubicTo(10, -20, 32, -6, 0, 14),
              pen,
            );
          case 2:
            canvas.drawCircle(Offset.zero, 13, pen);
            canvas.drawCircle(const Offset(-5, -3), 1, pen);
            canvas.drawCircle(const Offset(5, -3), 1, pen);
            canvas.drawPath(
              Path()
                ..moveTo(-7, 3)
                ..quadraticBezierTo(0, 11, 7, 3),
              pen,
            );
          case 3:
            canvas.drawPath(
              Path()
                ..moveTo(0, -16)
                ..lineTo(4, -4)
                ..lineTo(14, 0)
                ..lineTo(4, 4)
                ..lineTo(0, 16)
                ..lineTo(-4, 4)
                ..lineTo(-14, 0)
                ..lineTo(-4, -4)
                ..close(),
              pen,
            );
          default:
            canvas.drawOval(const Rect.fromLTWH(-19, -5, 38, 10), pen);
            canvas.drawCircle(Offset.zero, 11, pen);
        }
        canvas.drawCircle(const Offset(24, 18), 2, pen);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(Pattern oldDelegate) => false;
}

class VoiceSession extends ChangeNotifier {
  AudioPlayer? audio;
  String? file;
  double speed = 1;
  bool loading = false, closed = false;
  bool get playing =>
      audio?.playing == true &&
      audio?.processingState != ProcessingState.completed;
  void refresh() {
    if (!closed) notifyListeners();
  }

  Future<void> start(String name, VoidCallback fail) async {
    if (loading || closed) return;
    loading = true;
    try {
      final a = audio ??= AudioPlayer();
      if (file == name && playing) {
        await a.pause();
        return;
      }
      if (file != name) {
        await a.stop();
        if (closed) return;
        if (name == 'sample') {
          await a.setAsset('assets/demo.wav');
        } else {
          final dir = await getApplicationDocumentsDirectory();
          if (closed) return;
          await a.setFilePath('${dir.path}/$name');
        }
        if (closed) return;
        file = name;
      }
      if (a.processingState == ProcessingState.completed)
        await a.seek(Duration.zero);
      if (closed) return;
      unawaited(
        a
            .play()
            .catchError((Object _) {
              if (!closed) fail();
            })
            .whenComplete(refresh),
      );
    } catch (_) {
      if (!closed) fail();
    } finally {
      loading = false;
      refresh();
    }
  }

  void cycle() {
    speed = speed == 1
        ? 1.5
        : speed == 1.5
        ? 2
        : 1;
    audio?.setSpeed(speed);
    refresh();
  }

  void stop() {
    audio?.stop();
    file = null;
    refresh();
  }

  @override
  void dispose() {
    closed = true;
    audio?.dispose();
    super.dispose();
  }
}

extension ChatInterface on _Room {
  void playFile(String name) => session.start(name, () {
    if (mounted) h.notice('Аудио недоступно');
  });
  Widget playerStrip() => ListenableBuilder(
    listenable: session,
    builder: (_, child) {
      final name = session.file;
      if (name == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(10, 1, 10, 5),
        child: glass(
          Row(
            children: [
              act(
                session.playing
                    ? CupertinoIcons.pause_fill
                    : CupertinoIcons.play_fill,
                () => playFile(name),
                color: ink,
              ),
              Expanded(
                child: Column(
                  children: [
                    title(name == 'sample' ? h.names[i] : h.profile, 14),
                    Text(
                      'Голосовое сообщение',
                      style: TextStyle(fontSize: 11, color: soft),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: session.cycle,
                child: Text(
                  '${session.speed.toString().replaceAll(".0", "")}×',
                ),
              ),
              act(Icons.close, session.stop, color: ink),
            ],
          ),
        ),
      );
    },
  );
  Widget audioTile(String name, bool mine) => ListenableBuilder(
    listenable: session,
    builder: (_, child) {
      final active = name == session.file;
      final color = mine ? Colors.white : accent;
      return SizedBox(
        width: 168,
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: color,
              child: act(
                active && session.playing
                    ? CupertinoIcons.pause_fill
                    : CupertinoIcons.play_fill,
                () => playFile(name),
                color: mine ? Colors.deepPurple : Colors.white,
              ),
            ),
            gap(9),
            Expanded(
              child: StreamBuilder<Duration>(
                stream: active ? session.audio?.positionStream : null,
                builder: (_, snap) {
                  final pos = active
                      ? snap.data ?? Duration.zero
                      : Duration.zero;
                  final total = active
                      ? session.audio?.duration?.inMilliseconds ?? 0
                      : 0;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (var j = 0; j < 28; j++)
                            Container(
                              width: 2,
                              height: (4 + j * 13 % 19).toDouble(),
                              margin: const EdgeInsets.only(right: 2),
                              color: color.withValues(
                                alpha:
                                    total > 0 &&
                                        j * total < 28 * pos.inMilliseconds
                                    ? 1
                                    : .52,
                              ),
                            ),
                        ],
                      ),
                      Text(
                        active
                            ? '${pos.inMinutes}:${(pos.inSeconds % 60).toString().padLeft(2, "0")}'
                            : name == 'sample'
                            ? '0:12'
                            : 'Аудио',
                        style: TextStyle(fontSize: 11, color: color),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
  Widget roomTop() => toolbar(
    roundAction(CupertinoIcons.chevron_left, h.back),
    GestureDetector(
      onTap: () => h.kinds[i] == 0 ? h.find(i) : h.details(i),
      child: glass(
        SizedBox(
          width: MediaQuery.sizeOf(context).width * .45,
          height: 44,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              title(h.names[i], 16),
              if (h.kinds[i] != 0)
                Text(
                  h.kinds[i] == 2 ? 'Участники' : 'демо-чат',
                  style: TextStyle(color: soft, fontSize: 11),
                ),
            ],
          ),
        ),
      ),
    ),
    h.kinds[i] == 0
        ? roundAction(CupertinoIcons.search, () => h.find(i))
        : GestureDetector(
            onTap: () => h.details(i),
            child: h.avatar(i, radius: 20),
          ),
  );
  Widget bodyOf(String text, bool mine, int index) {
    if (index == -3) return audioTile('sample', false);
    if (RegExp(r'^voice:\d+\.m4a$').hasMatch(text))
      return audioTile(text.substring(6), mine);
    final cut = text.indexOf('\n');
    if (text.startsWith('↪ ') && cut > 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Colors.white12,
              border: Border(left: BorderSide(color: Colors.white, width: 3)),
            ),
            padding: const EdgeInsets.all(6),
            child: Text(
              text.substring(2, cut),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          gap(4),
          Text(
            text.substring(cut + 1),
            style: TextStyle(color: Colors.white, fontSize: h.fontSize),
          ),
        ],
      );
    }
    return content(text, mine: mine, size: h.fontSize);
  }

  Widget bubbleSkin(String s, bool mine, Widget child) {
    if (s.runes.where((r) => r != 0xfe0f).length == 1 &&
        RegExp(
          r'[\u{1F300}-\u{1FAFF}\u2600-\u27BF]',
          unicode: true,
        ).hasMatch(s)) {
      return Text(s, style: const TextStyle(fontSize: 88));
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17).copyWith(
          bottomRight: mine ? const Radius.circular(5) : null,
          bottomLeft: mine ? null : const Radius.circular(5),
        ),
        color: mine
            ? null
            : light
            ? Colors.white
            : const Color(0xee252430),
        gradient: mine
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xffa340d7), Color(0xff7252f8)],
              )
            : null,
      ),
      child: child,
    );
  }

  Future<void> emoji() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final value = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panel,
      builder: (c) => SafeArea(
        child: SizedBox(
          height: 285,
          child: GridView.count(
            crossAxisCount: 8,
            padding: const EdgeInsets.all(10),
            children: [
              for (final ch
                  in '❤️ 🥰 😍 👍 🙌 💐 💋 😉 😘 😂 🤝 🔥 🎁 🚀 🌹 👋 😁 😀 😇 😊 😏 🍑 👏 😭 🥹 💕 😌 🤔 😎 🥳 🙏 🤍 🤗 🤣 😅 😋 😁 💯 🎉 ✨ ⭐ 💜 🤩 😄 🐱 🌙 ☀️ 😴'
                      .split(' '))
                GestureDetector(
                  onTap: () => Navigator.pop(c, ch),
                  child: Center(
                    child: Text(ch, style: const TextStyle(fontSize: 27)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (value == null || !mounted) return;
    final range = field.selection;
    final start = range.isValid ? range.start : field.text.length;
    field.value = TextEditingValue(
      text: field.text.replaceRange(
        start,
        range.isValid ? range.end : start,
        value,
      ),
      selection: TextSelection.collapsed(offset: start + value.length),
    );
  }
}
