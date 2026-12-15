part of 'main.dart';

Widget portrait(int i, double s) {
  final row = i == 0 || i == 1 ? 628.0 : 1.0;
  final x = i == 2 || i == 0 ? 1.0 : 628.0;
  return crop(x, row, 624, 624, s);
}

Widget face(int i, [double s = 52]) => ClipOval(child: portrait(i, s));

BoxDecoration get canvasStyle =>
    light ? const BoxDecoration(color: Color(0xfff2f4f8)) : baseLight;
const baseLight = BoxDecoration(
  gradient: RadialGradient(
    center: Alignment(.47, -.96),
    radius: 1.35,
    colors: [Color(0xff0b1420), Color(0xff060b11), Color(0xff030509)],
    stops: [0, .55, 1],
  ),
);

class Light extends CustomPainter {
  final bool chat;
  const Light(this.chat);
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.save();
    c.clipRect(Offset.zero & s);
    void ribbon(Path p, Alignment from, Alignment to, bool upper) {
      final area = Offset.zero & s;
      final fill = Path.from(p)
        ..lineTo(w, upper ? 0 : h)
        ..lineTo(0, upper ? 0 : h)
        ..close();
      c.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: from,
            end: to,
            colors: const [
              Color(0xff101d2b),
              Color(0xff0c1119),
              Color(0xff090a0e),
              Color(0xff1a0b03),
            ],
          ).createShader(area),
      );
      for (final (width, blur, strength) in [
        (58.0, 37.0, .40),
        (22.0, 20.0, .7),
        (7.0, 6.0, 1.0),
        (3.0, 2.0, 1.0),
        (1.35, 0.0, 1.0),
      ]) {
        final hot = blur == 0
            ? const Color(0xfffff3a1)
            : blur < 3
            ? const Color(0xffffa100)
            : const Color(0xffff5100);
        final glow = LinearGradient(
          begin: from,
          end: to,
          stops: const [0, .24, .54, .74, .91, 1],
          colors: [
            const Color(0x00668abd),
            const Color(0x44516d98),
            const Color(0xffff5400).withValues(alpha: .72 * strength),
            hot.withValues(alpha: strength),
            hot.withValues(alpha: strength),
            const Color(0xffff5d00).withValues(alpha: .7 * strength),
          ],
        );
        c.drawPath(
          p,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..shader = glow.createShader(area)
            ..maskFilter = blur == 0
                ? null
                : MaskFilter.blur(BlurStyle.normal, blur),
        );
      }
    }

    if (!chat) {
      ribbon(
        Path()
          ..moveTo(0, h * .285)
          ..cubicTo(w * .155, h * .113, w * .435, h * .245, w * .684, h * .067)
          ..quadraticBezierTo(w * .792, -h * .035, w * 1.1, -h * .07),
        Alignment.topRight,
        Alignment.topLeft,
        true,
      );
    }
    final small = h < 310;
    final y =
        h *
        (small
            ? .49
            : chat
            ? .88
            : .684);
    ribbon(
      Path()
        ..moveTo(-w * .07, y + h * (small ? .63 : .105))
        ..cubicTo(
          w * .34,
          y - h * (small ? .4 : .105),
          w * .62,
          y + h * (small ? .255 : .09),
          w * 1.025,
          y - h * (small ? .39 : .098),
        ),
      Alignment.centerLeft,
      Alignment.centerRight,
      false,
    );
    c.restore();
  }

  @override
  bool shouldRepaint(Light old) => chat != old.chat;
}

class Envelope extends CustomPainter {
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 120);
    final p = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(4, 23, 112, 74),
          const Radius.circular(11),
        ),
      )
      ..moveTo(7, 28)
      ..lineTo(54, 61)
      ..quadraticBezierTo(60, 65, 66, 61)
      ..lineTo(113, 28);
    for (final (width, blur, shade) in [
      (23.0, 19.0, 0x55ff4d00),
      (12.0, 9.0, 0x99ff4700),
      (7.5, 3.5, 0xeeff6900),
      (6.0, 0.0, 0xffff8900),
      (2.1, 0.0, 0xffffb335),
    ]) {
      c.drawPath(
        p,
        Paint()
          ..color = Color(shade)
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = width
          ..maskFilter = blur == 0
              ? null
              : MaskFilter.blur(BlurStyle.normal, blur),
      );
    }
  }

  @override
  bool shouldRepaint(Envelope old) => false;
}

Widget logo([double s = 100]) => Center(
  widthFactor: 1,
  heightFactor: 1,
  child: CustomPaint(size: Size.square(s), painter: Envelope()),
);

Widget glass(
  Widget child, {
  bool hot = false,
  double radius = 22,
  bool nav = false,
  bool blur = true,
}) {
  final curve = BorderRadius.circular(radius);
  return DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: curve,
      boxShadow: [
        if (hot)
          const BoxShadow(
            color: Color(0x40ff6400),
            blurRadius: 16,
            spreadRadius: -2,
          ),
        if (nav || light)
          BoxShadow(
            color: light ? Colors.black12 : Colors.black54,
            blurRadius: 16,
          ),
      ],
    ),
    child: ClipRRect(
      borderRadius: curve,
      child: BackdropFilter(
        enabled: blur,
        filter: ui.ImageFilter.blur(sigmaX: 13, sigmaY: 13),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: curve,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, .09, .37, .83, 1],
              colors: hot
                  ? const [
                      Color(0xffffaf49),
                      Color(0xffff9b26),
                      Color(0xffff8108),
                      Color(0xffee6100),
                      Color(0xffff7206),
                    ]
                  : List<Color>.filled(
                      5,
                      light
                          ? (nav
                                ? const Color(0xdff6f6f7)
                                : const Color(0xdde8e8ed))
                          : (nav
                                ? const Color(0xcf192433)
                                : const Color(0xd51b2533)),
                    ),
            ),
          ),
          child: CustomPaint(
            foregroundPainter: EdgeLight(radius, hot),
            child: child,
          ),
        ),
      ),
    ),
  );
}

class EdgeLight extends CustomPainter {
  final double radius;
  final bool hot;
  EdgeLight(this.radius, this.hot);
  @override
  void paint(Canvas c, Size size) {
    final rect = (Offset.zero & size).deflate(.55);
    if (rect.isEmpty) return;
    c.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .85
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            hot ? const Color(0xffffe0ad) : Colors.white24,
            Colors.white10,
            Colors.transparent,
            Colors.white12,
            Colors.white24,
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(EdgeLight old) => old.hot != hot || old.radius != radius;
}

class Press extends StatefulWidget {
  final Widget child;
  final VoidCallback run;
  const Press(this.run, this.child, {super.key});
  @override
  State<Press> createState() => _Press();
}

class _Press extends State<Press> {
  bool down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => setState(() => down = true),
    onTapCancel: () => setState(() => down = false),
    onTapUp: (_) => setState(() => down = false),
    onTap: () {
      HapticFeedback.selectionClick();
      widget.run();
    },
    child: AnimatedScale(
      duration: Duration(milliseconds: down ? 75 : 215),
      curve: Curves.easeOutCubic,
      scale: down ? .964 : 1,
      child: widget.child,
    ),
  );
}

Widget medallion(IconData icon) => Center(
  child: glass(
    Container(
      width: 112,
      height: 112,
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, .58),
          colors: [Color(0x60ed5b00), Colors.transparent],
        ),
      ),
      child: Icon(
        icon,
        size: 61,
        color: orange,
        shadows: const [Shadow(blurRadius: 20, color: Color(0x99ff4d00))],
      ),
    ),
    radius: 56,
  ),
);
Widget dial(String key) => SizedBox(
  height: 55,
  child: Center(
    child: key == '<'
        ? const Icon(CupertinoIcons.delete_left)
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                key,
                style: const TextStyle(
                  fontSize: 23,
                  height: 1.08,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (key != '0' && key != '1')
                Text(
                  const [
                    '',
                    '',
                    'ABC',
                    'DEF',
                    'GHI',
                    'JKL',
                    'MNO',
                    'PQRS',
                    'TUV',
                    'WXYZ',
                  ][int.parse(key)],
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
            ],
          ),
  ),
);

class Rings extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (final (r, angle) in [(68.0, .7), (101.0, 1.25), (135.0, 2.35)]) {
      final rect = Rect.fromCircle(center: center, radius: r);
      for (final (w, b) in [(20.0, 19.0), (6.0, 6.0), (1.25, 0.0)]) {
        final palette = SweepGradient(
          transform: GradientRotation(angle),
          colors: [
            b == 0 ? const Color(0xffffd160) : const Color(0xffff5c00),
            const Color(0x80ff5b00),
            const Color(0x220d1524),
            const Color(0x44354b62),
            const Color(0x44355165),
            const Color(0xaaff4900),
            b == 0 ? const Color(0xffffd160) : const Color(0xffff5c00),
          ],
        );
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w
            ..shader = palette.createShader(rect)
            ..maskFilter = b == 0 ? null : MaskFilter.blur(BlurStyle.normal, b),
        );
      }
    }
  }

  @override
  bool shouldRepaint(Rings old) => false;
}

Widget emptyState(IconData icon, String heading, String description) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 34),
  child: Column(
    children: [
      Container(
        width: 66,
        height: 66,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: orange.withValues(alpha: .12),
        ),
        child: Icon(icon, color: accent, size: 31),
      ),
      gap(14),
      Text(
        heading,
        textAlign: TextAlign.center,
        style: TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.w600),
      ),
      gap(7),
      Text(
        description,
        textAlign: TextAlign.center,
        style: TextStyle(color: soft, height: 1.35, fontSize: 14),
      ),
    ],
  ),
);
