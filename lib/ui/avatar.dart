import 'dart:math' as math;
import 'package:flutter/material.dart';

const kAvatarNames = [
  'Cyclops',
  'Fuzzy',
  'Spike',
  'Jelly',
  'Horns',
  'Tentacle',
  'Toothy',
  'Static'
];
const kSkinNames = ['Original', 'Ocean', 'Berry', 'Sunny', 'Mono', 'Gold'];
const kTeeNames = [
  'No shirt',
  'Coral tee',
  'Lime tee',
  'Stripes',
  'Hotmic tee',
  'Egypt flag',
  'Pyramids',
  'Host crown'
];
const kBgNames = [
  'Midnight',
  'Sunset',
  'Lagoon',
  'Lilac',
  'Graphite',
  'Meadow'
];
const kMicNames = ['Classic', 'Vintage', 'Neon', 'Gold'];

const kLockAvatar = {6, 7};
const kLockSkin = {5};
const kLockTee = {6, 7};
const kLockBg = {4, 5};
const kLockMic = {3};

const kTile = [
  Color(0xFFD8F5E6),
  Color(0xFFE9E0FF),
  Color(0xFFFFE3CF),
  Color(0xFFD9E8FF),
  Color(0xFFFFD9E3),
  Color(0xFFD2F1EE),
  Color(0xFFFFF1C2),
  Color(0xFFEFE8FF),
];

// ------------------------------------------------------------ سكن الشخصية (تدوير ألوان)
Color tint(Color c, int skin) {
  if (skin == 0) return c;
  final r = c.red / 255, g = c.green / 255, b = c.blue / 255;
  double cl(double v) => v.clamp(0.0, 1.0);
  Color mk(double nr, double ng, double nb) => Color.fromRGBO(
      (cl(nr) * 255).round(),
      (cl(ng) * 255).round(),
      (cl(nb) * 255).round(),
      c.alpha / 255);
  Color hue(double deg) {
    final rad = deg * math.pi / 180;
    final co = math.cos(rad), si = math.sin(rad);
    return mk(
      (0.213 + co * 0.787 - si * 0.213) * r +
          (0.715 - co * 0.715 - si * 0.715) * g +
          (0.072 - co * 0.072 + si * 0.928) * b,
      (0.213 - co * 0.213 + si * 0.143) * r +
          (0.715 + co * 0.285 + si * 0.140) * g +
          (0.072 - co * 0.072 - si * 0.283) * b,
      (0.213 - co * 0.213 - si * 0.787) * r +
          (0.715 - co * 0.715 + si * 0.715) * g +
          (0.072 + co * 0.928 + si * 0.072) * b,
    );
  }

  switch (skin) {
    case 1:
      return hue(150);
    case 2:
      return hue(290);
    case 3:
      return hue(70);
    case 4:
      final l = 0.2126 * r + 0.7152 * g + 0.0722 * b;
      return mk(l, l, l);
    default:
      return mk(0.393 * r + 0.769 * g + 0.189 * b,
          0.349 * r + 0.686 * g + 0.168 * b, 0.272 * r + 0.534 * g + 0.131 * b);
  }
}

// ------------------------------------------------------------ أدوات الرسم (إحداثيات 48 x 56)
Paint _fill(Color c) => Paint()..color = c;
Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

void _circ(Canvas cv, double x, double y, double r, Color c) =>
    cv.drawCircle(Offset(x, y), r, _fill(c));
void _ov(Canvas cv, double x, double y, double rx, double ry, Color c) =>
    cv.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
        _fill(c));
void _rr(
        Canvas cv, double x, double y, double w, double h, double r, Color c) =>
    cv.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        _fill(c));
void _poly(Canvas cv, Color c, List<double> p) {
  final path = Path()..moveTo(p[0], p[1]);
  for (var i = 2; i < p.length; i += 2) {
    path.lineTo(p[i], p[i + 1]);
  }
  path.close();
  cv.drawPath(path, _fill(c));
}

void _ln(Canvas cv, Color c, double w, double x1, double y1, double x2,
        double y2) =>
    cv.drawLine(Offset(x1, y1), Offset(x2, y2), _stroke(c, w));
void _quad(Canvas cv, Color c, double w, double x0, double y0, double x1,
        double y1, double x2, double y2) =>
    cv.drawPath(
        Path()
          ..moveTo(x0, y0)
          ..quadraticBezierTo(x1, y1, x2, y2),
        _stroke(c, w));
void _quadFill(Canvas cv, Color c, double x0, double y0, double x1, double y1,
        double x2, double y2) =>
    cv.drawPath(
        Path()
          ..moveTo(x0, y0)
          ..quadraticBezierTo(x1, y1, x2, y2)
          ..close(),
        _fill(c));

// ------------------------------------------------------------ الوحوش
void _monster(Canvas cv, int i, Color Function(Color) t) {
  Color c(int h) => t(Color(0xFF000000 | h));
  final ink = c(0x1B1B1B), wh = c(0xFFFFFF);
  void eye(double x, double y, double r, double p) {
    _circ(cv, x, y, r, wh);
    _circ(cv, x + 0.4, y + 0.6, p, ink);
  }

  switch (i) {
    case 0: // Cyclops
      _poly(cv, c(0x2E8F61), [13, 14, 15, 5, 21, 12]);
      _poly(cv, c(0x2E8F61), [35, 14, 33, 5, 27, 12]);
      _circ(cv, 24, 27, 16, c(0x4FC38A));
      _circ(cv, 24, 25, 8.5, wh);
      _circ(cv, 24, 25.5, 4.4, ink);
      _circ(cv, 22.4, 23.8, 1.4, wh);
      _quad(cv, ink, 2, 18, 36, 24, 40.5, 30, 36);
      break;
    case 1: // Fuzzy
      for (var n = 0; n < 12; n++) {
        final a = n * math.pi / 6;
        _circ(cv, 24 + 15.5 * math.cos(a), 26 + 15.5 * math.sin(a), 4.6,
            c(0x9B7BE8));
      }
      _circ(cv, 24, 26, 15, c(0x9B7BE8));
      eye(18, 24, 4.6, 2.2);
      eye(30, 24, 4.6, 2.2);
      _quadFill(cv, ink, 17, 32, 24, 38.5, 31, 32);
      _poly(cv, wh, [19.5, 32.4, 22, 32.6, 20.8, 35]);
      _poly(cv, wh, [26, 32.6, 28.5, 32.4, 27.2, 35]);
      break;
    case 2: // Spike
      _poly(cv, c(0xC9501A), [11, 19, 14, 6, 20, 15]);
      _poly(cv, c(0xC9501A), [19, 15, 24, 3, 29, 15]);
      _poly(cv, c(0xC9501A), [28, 15, 34, 6, 37, 19]);
      _ov(cv, 24, 28, 15.5, 14, c(0xFF8A3D));
      eye(18, 26, 4.2, 2);
      eye(30, 26, 4.2, 2);
      _quadFill(cv, ink, 15, 33, 24, 43, 33, 33);
      _poly(cv, wh, [17.5, 33.8, 21, 34.4, 19, 38]);
      _poly(cv, wh, [27, 34.4, 30.5, 33.8, 29, 38]);
      break;
    case 3: // Jelly
      final ghost = Path()
        ..moveTo(9, 40)
        ..lineTo(9, 24)
        ..arcTo(const Rect.fromLTRB(9, 9, 39, 39), math.pi, math.pi, false)
        ..lineTo(39, 40)
        ..quadraticBezierTo(35.25, 36, 31.5, 40)
        ..quadraticBezierTo(27.75, 44, 24, 40)
        ..quadraticBezierTo(20.25, 36, 16.5, 40)
        ..quadraticBezierTo(12.75, 44, 9, 40)
        ..close();
      cv.drawPath(ghost, _fill(c(0x6EA8FF)));
      _ln(cv, ink, 1.8, 24, 9, 24, 3.5);
      _circ(cv, 24, 3.2, 2.4, c(0xFFD34D));
      _circ(cv, 18, 24, 2.6, ink);
      _circ(cv, 30, 24, 2.6, ink);
      _ov(cv, 24, 32, 3.6, 3, ink);
      _ov(cv, 14, 30, 2.4, 1.6, c(0xFFB3C7));
      _ov(cv, 34, 30, 2.4, 1.6, c(0xFFB3C7));
      break;
    case 4: // Horns
      _quadFillTwo(cv, c(0xFFD34D), 13, 19, 4, 9, 13, 4, 11, 12, 18, 15);
      _quadFillTwo(cv, c(0xFFD34D), 35, 19, 44, 9, 35, 4, 37, 12, 30, 15);
      _circ(cv, 24, 28, 15.5, c(0xF0668A));
      _quad(cv, ink, 2, 14.5, 26, 18, 30, 21.5, 26);
      _quad(cv, ink, 2, 26.5, 26, 30, 30, 33.5, 26);
      _quad(cv, ink, 2, 19, 34.5, 24, 38, 29, 34.5);
      _poly(cv, wh, [26.5, 36, 29, 35, 28.2, 39.5]);
      break;
    case 5: // Tentacle
      final teal = c(0x2FB5B0);
      _ov(cv, 13, 35, 3.4, 7.5, teal);
      _ov(cv, 24, 38, 3.4, 8, teal);
      _ov(cv, 35, 35, 3.4, 7.5, teal);
      cv.drawPath(
          Path()
            ..moveTo(8, 30)
            ..arcTo(const Rect.fromLTRB(8, 15, 40, 45), math.pi, math.pi, false)
            ..close(),
          _fill(teal));
      _ln(cv, teal, 3, 18, 16, 16, 8);
      _ln(cv, teal, 3, 30, 16, 32, 8);
      eye(16, 7, 4.4, 2);
      eye(32, 7, 4.4, 2);
      _quad(cv, ink, 2, 18, 26, 24, 31, 30, 26);
      break;
    case 6: // Toothy
      _rr(cv, 7, 11, 34, 31, 14, c(0xFFC83D));
      eye(17, 21, 4.6, 2.2);
      eye(31, 21, 4.6, 2.2);
      _quadFill(cv, c(0x7A1F2B), 12, 29, 24, 45, 36, 29);
      _poly(cv, wh, [14.5, 29.6, 18, 29.8, 16.2, 34]);
      _poly(cv, wh, [20, 31, 23.5, 31.4, 21.6, 35.6]);
      _poly(cv, wh, [24.5, 31.4, 28, 31, 26.4, 35.6]);
      _poly(cv, wh, [30, 29.8, 33.5, 29.6, 31.8, 34]);
      break;
    default: // Static
      _poly(cv, c(0xFFD34D),
          [11, 18, 15, 7, 19, 15, 24, 4, 28, 15, 33, 7, 37, 18]);
      _circ(cv, 24, 28, 15.5, c(0xC9B6FF));
      _circ(cv, 18, 27, 2.5, ink);
      _circ(cv, 30, 27, 2.5, ink);
      _circ(cv, 13, 32, 2.8, c(0xFF9EC0));
      _circ(cv, 35, 32, 2.8, c(0xFF9EC0));
      _quad(cv, ink, 2, 20.5, 33.5, 24, 37, 27.5, 33.5);
  }
}

void _quadFillTwo(
    Canvas cv,
    Color c,
    double x0,
    double y0,
    double ax,
    double ay,
    double bx,
    double by,
    double cx,
    double cy,
    double dx,
    double dy) {
  cv.drawPath(
    Path()
      ..moveTo(x0, y0)
      ..quadraticBezierTo(ax, ay, bx, by)
      ..quadraticBezierTo(cx, cy, dx, dy)
      ..close(),
    _fill(c),
  );
}

// ------------------------------------------------------------ التيشيرتات
Path _body() => Path()
  ..moveTo(7, 56)
  ..lineTo(8, 47)
  ..quadraticBezierTo(9.5, 41, 17, 39)
  ..lineTo(31, 39)
  ..quadraticBezierTo(38.5, 41, 40, 47)
  ..lineTo(41, 56)
  ..close();

void _neck(Canvas cv) =>
    _quadFill(cv, const Color(0x33000000), 19, 39, 24, 45.5, 29, 39);

void _eagle(Canvas cv) {
  const gold = Color(0xFFC8A12A);
  _ov(cv, 24, 48.4, 1.6, 2.3, gold);
  _circ(cv, 24, 45.7, 1.1, gold);
  _poly(cv, gold, [22.5, 47.4, 18.2, 45.8, 19.2, 49.3, 21.9, 50]);
  _poly(cv, gold, [25.5, 47.4, 29.8, 45.8, 28.8, 49.3, 26.1, 50]);
  _poly(cv, gold, [23, 50.4, 25, 50.4, 24, 52.4]);
}

void _tee(Canvas cv, int t) {
  const ink = Color(0xFF1B1B1B);
  void body(Color c) => cv.drawPath(_body(), _fill(c));
  switch (t) {
    case 0:
      break;
    case 1:
      body(const Color(0xFFFF5A3C));
      _neck(cv);
      break;
    case 2:
      body(const Color(0xFFD7F25C));
      _neck(cv);
      break;
    case 3:
      cv.save();
      cv.clipPath(_body());
      cv.drawRect(const Rect.fromLTWH(0, 38, 48, 18), _fill(Colors.white));
      for (var y = 41.0; y < 56; y += 4) {
        cv.drawRect(Rect.fromLTWH(0, y, 48, 2), _fill(const Color(0xFF2B3A67)));
      }
      cv.restore();
      _neck(cv);
      break;
    case 4:
      body(ink);
      const lime = Color(0xFFD7F25C);
      _rr(cv, 22.4, 43.5, 3.2, 6, 1.6, lime);
      cv.drawPath(
          Path()
            ..moveTo(27.2, 48)
            ..arcTo(
                const Rect.fromLTRB(20.8, 44.8, 27.2, 51.2), 0, math.pi, false),
          _stroke(lime, 1));
      _ln(cv, lime, 1, 24, 51.2, 24, 53);
      _neck(cv);
      break;
    case 5: // علم مصر كامل على التيشيرت كله: أحمر / أبيض / أسود + النسر
      cv.save();
      cv.clipPath(_body());
      cv.drawRect(
          const Rect.fromLTWH(0, 38, 48, 7), _fill(const Color(0xFFCE1126)));
      cv.drawRect(const Rect.fromLTWH(0, 45, 48, 6), _fill(Colors.white));
      cv.drawRect(const Rect.fromLTWH(0, 51, 48, 6), _fill(Colors.black));
      _eagle(cv);
      cv.restore();
      _neck(cv);
      break;
    case 6:
      body(const Color(0xFF2B3A67));
      _poly(cv, const Color(0xFFF2B84B), [17, 54, 22.5, 46, 28, 54]);
      _poly(cv, const Color(0xFFD9962B), [24, 54, 28.5, 48.5, 33, 54]);
      _circ(cv, 32, 45, 1.7, const Color(0xFFFFE08A));
      _neck(cv);
      break;
    default:
      body(ink);
      const gold = Color(0xFFF5B301);
      _poly(cv, gold,
          [18, 52, 19, 46, 21.5, 49, 24, 45, 26.5, 49, 29, 46, 30, 52]);
      _rr(cv, 18, 52, 12, 1.6, 0.8, gold);
      _neck(cv);
  }
}

// ------------------------------------------------------------ Widgets
class _BustPainter extends CustomPainter {
  final int avatar, skin, tee;
  _BustPainter(this.avatar, this.skin, this.tee);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48);
    _tee(canvas, tee);
    _monster(canvas, avatar, (c) => tint(c, skin));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BustPainter o) =>
      o.avatar != avatar || o.skin != skin || o.tee != tee;
}

/// نص جسم الشخصية: الراس + التيشيرت
class Bust extends StatelessWidget {
  final int avatar, skin, tee;
  final double width;
  const Bust(
      {super.key,
      required this.avatar,
      required this.skin,
      required this.tee,
      required this.width});
  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size(width, width * 56 / 48),
      painter:
          _BustPainter(avatar.clamp(0, 7), skin.clamp(0, 5), tee.clamp(0, 7)));
}

/// مربع بلون فاتح + الشخصية جواه (للغرف وجهات الاتصال)
class AvatarTile extends StatelessWidget {
  final int avatar, skin, tee;
  final double size;
  const AvatarTile(
      {super.key,
      required this.avatar,
      this.skin = 0,
      this.tee = 0,
      this.size = 40});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.topCenter,
        padding: EdgeInsets.only(top: size * 0.08),
        decoration: BoxDecoration(
            color: kTile[avatar.clamp(0, 7)],
            borderRadius: BorderRadius.circular(size * 0.3)),
        child: Bust(avatar: avatar, skin: skin, tee: tee, width: size * 0.8),
      );
}

class _TeePainter extends CustomPainter {
  final int tee;
  _TeePainter(this.tee);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 42);
    canvas.translate(-3, -37);
    if (tee == 0) {
      final metrics = _body().computeMetrics();
      final p = _stroke(const Color(0xFFB9B2A3), 1);
      for (final m in metrics) {
        var d = 0.0;
        while (d < m.length) {
          canvas.drawPath(m.extractPath(d, math.min(d + 2, m.length)), p);
          d += 4;
        }
      }
    } else {
      _tee(canvas, tee);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TeePainter o) => o.tee != tee;
}

class TeeIcon extends StatelessWidget {
  final int tee;
  final double width;
  const TeeIcon({super.key, required this.tee, required this.width});
  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size(width, width * 19 / 42), painter: _TeePainter(tee));
}

class _BgPainter extends CustomPainter {
  final int i;
  _BgPainter(this.i);
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    Shader grad(List<int> cols) => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [for (final c in cols) Color(0xFF000000 | c)],
        ).createShader(r);
    switch (i) {
      case 0:
        canvas.drawRect(r, _fill(const Color(0xFF1B1B1B)));
        final dot = _fill(Colors.white.withOpacity(0.2));
        for (var y = 6.0; y < s.height; y += 12) {
          for (var x = 6.0; x < s.width; x += 12) {
            canvas.drawCircle(Offset(x, y), 1.4, dot);
          }
        }
        break;
      case 1:
        canvas.drawRect(
            r, Paint()..shader = grad([0x6E2A22, 0xAE4B2D, 0xE0A15C]));
        break;
      case 2:
        canvas.drawRect(r, Paint()..shader = grad([0x12303A, 0x2B7A86]));
        break;
      case 3:
        canvas.drawRect(r, Paint()..shader = grad([0x4B3A8C, 0x9B86E0]));
        break;
      case 4:
        canvas.drawRect(r, _fill(const Color(0xFF2A2A2A)));
        final l = _stroke(Colors.white.withOpacity(0.08), 1);
        for (var x = 0.0; x < s.width; x += 14) {
          canvas.drawLine(Offset(x, 0), Offset(x, s.height), l);
        }
        for (var y = 0.0; y < s.height; y += 14) {
          canvas.drawLine(Offset(0, y), Offset(s.width, y), l);
        }
        break;
      default:
        canvas.drawRect(r, Paint()..shader = grad([0x2D3A0A, 0x9BC22C]));
    }
  }

  @override
  bool shouldRepaint(_BgPainter o) => o.i != i;
}

/// خلفية كارت الهوية (Midnight / Sunset / Lagoon / Lilac / Graphite / Meadow)
class BgFill extends StatelessWidget {
  final int index;
  const BgFill({super.key, required this.index});
  @override
  Widget build(BuildContext context) => CustomPaint(
      painter: _BgPainter(index.clamp(0, 5)), child: const SizedBox.expand());
}
