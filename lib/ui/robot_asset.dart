import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

/// Canonical robot renderer. Every visible layer is derived from Supabase
/// avatar_items.asset_key / avatar_equipment, never from Ether mock state.
class RobotAssetPreview extends StatelessWidget {
  final Map<String, dynamic>? item;
  final List<Map<String, dynamic>> equipment;
  final double size;

  const RobotAssetPreview({
    super.key,
    this.item,
    this.equipment = const [],
    this.size = 86,
  });

  Map<String, String> get _layers {
    final result = <String, String>{};
    for (final row in equipment) {
      final category = row['category']?.toString();
      final asset = row['asset_key']?.toString();
      if (category != null && asset != null) result[category] = asset;
    }
    if (item != null) {
      final category = item!['category']?.toString();
      final asset = item!['asset_key']?.toString();
      if (category != null && asset != null) result[category] = asset;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _RobotPainter(_layers),
      );
}

class _RobotPainter extends CustomPainter {
  final Map<String, String> layers;
  _RobotPainter(this.layers);

  String key(String category, [String fallback = 'none']) =>
      (layers[category] ?? '').split('/').last.isEmpty
          ? fallback
          : layers[category]!.split('/').last;

  Color bodyColor() => switch (key('body', 'mint')) {
        'coral' => const Color(0xFFFF8A6B),
        'honey' => const Color(0xFFFFC93C),
        'blue' => const Color(0xFF6FA0FF),
        'lilac' => const Color(0xFFB49CE8),
        'pink' => const Color(0xFFFF9EC4),
        'lime' => const Color(0xFFB5E04A),
        'white' => const Color(0xFFECEAF2),
        'graph' => const Color(0xFF5A5E72),
        'gold' => const Color(0xFFE8C45A),
        _ => const Color(0xFF5CE0B8),
      };

  Color backgroundColor() => switch (key('bg', 'dark')) {
        'mint' => const Color(0xFFBFE8D6),
        'lilac' => const Color(0xFFD9CCF2),
        'peach' => const Color(0xFFFAD3C4),
        'sun' => const Color(0xFFFFE9A8),
        'pinkb' => const Color(0xFFF8C9DB),
        'sky' => const Color(0xFFBFD9FF),
        'night' => const Color(0xFF1F2A44),
        _ => const Color(0xFF2A2C38),
      };

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = size.center(Offset.zero);
    final body = bodyColor();
    final bg = backgroundColor();
    final darkBody = body.computeLuminance() > .55 ? inkC : Colors.white;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: s * .96, height: s * .96),
        Radius.circular(s * .25),
      ),
      Paint()..color = bg.withValues(alpha: .95),
    );

    _drawBackgroundPattern(canvas, size, bg);
    _drawFx(canvas, c, s);

    final robot = Rect.fromCenter(
      center: Offset(c.dx, c.dy + s * .08),
      width: s * .56,
      height: s * .55,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(robot, Radius.circular(s * .17)),
      Paint()..color = body,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          robot.deflate(s * .025), Radius.circular(s * .14)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .018
        ..color = Colors.white.withValues(alpha: .62),
    );

    _drawSkin(canvas, robot, body);
    _drawOutfit(canvas, robot, s, darkBody);
    _drawFace(canvas, robot, s, darkBody);
    _drawGlasses(canvas, robot, s);
    _drawHead(canvas, robot, s, darkBody);
    _drawAntenna(canvas, robot, s);
  }

  void _drawBackgroundPattern(Canvas canvas, Size size, Color bg) {
    final skin = key('skin');
    if (skin == 'none') return;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .18)
      ..strokeWidth = math.max(1, size.width * .018);
    final step = size.width / 5;
    for (var i = -5; i < 10; i++) {
      final x = i * step;
      if (skin == 'stripes' || skin == 'zigzag' || skin == 'camo') {
        canvas.drawLine(
            Offset(x, 0), Offset(x + size.height, size.height), paint);
      } else if (skin == 'dots' || skin == 'stars' || skin == 'hearts') {
        canvas.drawCircle(Offset(x, step * 2), size.width * .025, paint);
        canvas.drawCircle(
            Offset(x + step / 2, step * 3.5), size.width * .02, paint);
      } else if (skin == 'checker') {
        for (var y = 0; y < 6; y++) {
          if ((i + y).isEven) {
            canvas.drawRect(Rect.fromLTWH(x, y * step, step, step), paint);
          }
        }
      } else if (skin == 'circuit' || skin == 'flames' || skin == 'galaxy') {
        canvas.drawCircle(
            Offset(x, size.height * .65), size.width * .07, paint);
      }
    }
  }

  void _drawSkin(Canvas canvas, Rect robot, Color body) {
    final skin = key('skin');
    if (skin == 'galaxy') {
      canvas.drawCircle(robot.center, robot.width * .28,
          Paint()..color = const Color(0xFF7257B8).withValues(alpha: .32));
    }
    if (skin == 'flames') {
      final p = Paint()..color = const Color(0xFFFF5C35).withValues(alpha: .6);
      canvas.drawOval(
          Rect.fromLTWH(robot.left, robot.bottom - robot.height * .22,
              robot.width, robot.height * .25),
          p);
    }
  }

  void _drawFace(Canvas canvas, Rect r, double s, Color dark) {
    final face = key('face', 'happy');
    final eyeY = r.top + r.height * .38;
    final eye = Paint()..color = dark;
    final left = Offset(r.left + r.width * .34, eyeY);
    final right = Offset(r.left + r.width * .66, eyeY);
    if (face == 'sleepy') {
      canvas.drawLine(
          left.translate(-s * .04, 0), left.translate(s * .04, 0), eye);
      canvas.drawLine(
          right.translate(-s * .04, 0), right.translate(s * .04, 0), eye);
    } else if (face == 'starry' || face == 'wow') {
      canvas.drawCircle(left, s * .045, eye);
      canvas.drawCircle(right, s * .045, eye);
      if (face == 'starry') {
        canvas.drawCircle(left, s * .018, Paint()..color = Colors.white);
        canvas.drawCircle(right, s * .018, Paint()..color = Colors.white);
      }
    } else {
      canvas.drawCircle(left, s * .025, eye);
      canvas.drawCircle(right, s * .025, eye);
    }
    final mouth = Paint()
      ..color = dark
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * .018
      ..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(r.left + r.width * .38, r.top + r.height * .62);
    if (face == 'angry') {
      path.lineTo(r.left + r.width * .62, r.top + r.height * .59);
    } else if (face == 'wow') {
      canvas.drawCircle(
          Offset(r.center.dx, r.top + r.height * .62), s * .035, mouth);
    } else {
      path.quadraticBezierTo(r.center.dx, r.top + r.height * .72,
          r.left + r.width * .62, r.top + r.height * .62);
      canvas.drawPath(path, mouth);
    }
  }

  void _drawGlasses(Canvas canvas, Rect r, double s) {
    final glass = key('glass');
    if (glass == 'none') return;
    final p = Paint()
      ..color = glass == 'cyber' ? const Color(0xFF58F2E0) : inkC
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * .025;
    final y = r.top + r.height * .38;
    final w = r.width * .22;
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(r.center.dx - r.width * .17, y),
            width: w,
            height: w * .62),
        p);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(r.center.dx + r.width * .17, y),
            width: w,
            height: w * .62),
        p);
    canvas.drawLine(Offset(r.center.dx - r.width * .06, y),
        Offset(r.center.dx + r.width * .06, y), p);
  }

  void _drawHead(Canvas canvas, Rect r, double s, Color dark) {
    final head = key('head');
    if (head == 'none') return;
    final p = Paint()..color = head == 'crown' ? const Color(0xFFFFC93C) : dark;
    if (head == 'crown') {
      final path = Path()
        ..moveTo(r.left + r.width * .2, r.top + s * .02)
        ..lineTo(r.left + r.width * .34, r.top - s * .12)
        ..lineTo(r.center.dx, r.top + s * .01)
        ..lineTo(r.left + r.width * .66, r.top - s * .12)
        ..lineTo(r.right - r.width * .2, r.top + s * .02)
        ..close();
      canvas.drawPath(path, p);
    } else if (head == 'horns') {
      canvas.drawCircle(
          Offset(r.left + r.width * .18, r.top + s * .02), s * .08, p);
      canvas.drawCircle(
          Offset(r.right - r.width * .18, r.top + s * .02), s * .08, p);
    } else {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(r.left + r.width * .08, r.top - s * .04,
                  r.width * .84, s * .1),
              Radius.circular(s * .04)),
          p);
    }
  }

  void _drawOutfit(Canvas canvas, Rect r, double s, Color dark) {
    final outfit = key('outfit');
    if (outfit == 'none') return;
    final p = Paint()
      ..color = outfit == 'armor'
          ? const Color(0xFF8C9AAF)
          : dark.withValues(alpha: .72);
    if (outfit == 'cape') {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(r.left - s * .04, r.bottom - s * .16,
                  r.width + s * .08, s * .14),
              Radius.circular(s * .04)),
          p);
    } else {
      canvas.drawRect(
          Rect.fromLTWH(r.left, r.bottom - s * .16, r.width, s * .16), p);
      if (outfit == 'tie') {
        canvas.drawPath(
            Path()
              ..moveTo(r.center.dx, r.bottom - s * .15)
              ..lineTo(r.center.dx - s * .035, r.bottom)
              ..lineTo(r.center.dx + s * .035, r.bottom)
              ..close(),
            Paint()..color = const Color(0xFFE5484D));
      }
    }
  }

  void _drawAntenna(Canvas canvas, Rect r, double s) {
    final ant = key('ant', 'ball');
    if (ant == 'none') return;
    final p = Paint()
      ..color = ant == 'bolt' ? const Color(0xFFFFC93C) : Colors.white
      ..strokeWidth = s * .018
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
        Offset(r.center.dx, r.top), Offset(r.center.dx, r.top - s * .13), p);
    canvas.drawCircle(Offset(r.center.dx, r.top - s * .16), s * .045,
        Paint()..color = p.color);
  }

  void _drawFx(Canvas canvas, Offset c, double s) {
    final fx = key('fx');
    if (fx == 'none') return;
    final p = Paint()
      ..color = fx == 'aura'
          ? const Color(0xFFB49CE8).withValues(alpha: .65)
          : Colors.white.withValues(alpha: .8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * .018;
    final n = fx == 'sparkle' || fx == 'aura' ? 8 : 5;
    for (var i = 0; i < n; i++) {
      final a = i * math.pi * 2 / n;
      final from = c + Offset(math.cos(a), math.sin(a)) * s * .38;
      final to = c + Offset(math.cos(a), math.sin(a)) * s * .47;
      canvas.drawLine(from, to, p);
    }
  }

  @override
  bool shouldRepaint(_RobotPainter oldDelegate) => oldDelegate.layers != layers;
}
