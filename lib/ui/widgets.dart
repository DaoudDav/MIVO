import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/voice.dart';
import '../theme.dart';
import 'avatar.dart';

/// كارت Bento (ابيض/داكن، أو بلون فاتح لو bg اتحدد)
class Tile extends StatelessWidget {
  final Color? bg, fg;
  final EdgeInsets pad;
  final double radius;
  final Widget child;
  final VoidCallback? onTap;
  const Tile(
      {super.key,
      this.bg,
      this.fg,
      this.pad = const EdgeInsets.all(14),
      this.radius = 12,
      this.onTap,
      required this.child});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final text = fg ?? (bg != null ? inkC : p.tx);
    Widget w = Container(
      padding: pad,
      decoration: BoxDecoration(
          color: bg ?? p.card, borderRadius: BorderRadius.circular(radius)),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: text),
        child: IconTheme.merge(data: IconThemeData(color: text), child: child),
      ),
    );
    if (onTap != null)
      w = GestureDetector(
          behavior: HitTestBehavior.opaque, onTap: onTap, child: w);
    return w;
  }
}

class Cap extends StatelessWidget {
  final String t;
  final Color? color;
  const Cap(this.t, {super.key, this.color});
  @override
  Widget build(BuildContext context) {
    final base =
        color ?? DefaultTextStyle.of(context).style.color ?? Pal.of(context).tx;
    return Text(t.toUpperCase(),
        style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
            color: color == null ? base.withOpacity(0.7) : base));
  }
}

class GoButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool ink;
  const GoButton(this.label, {super.key, this.onTap, this.ink = false});
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
            color: ink ? p.ink : p.acc, borderRadius: BorderRadius.circular(8)),
        child: Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: ink ? p.onInk : Colors.white)),
      ),
    );
  }
}

/// عدّاد مستوى الصوت
class LevelBars extends StatefulWidget {
  final bool active;
  final Color color;
  final int bars;
  final double height;
  const LevelBars(
      {super.key,
      required this.active,
      required this.color,
      this.bars = 4,
      this.height = 16});
  @override
  State<LevelBars> createState() => _LevelBarsState();
}

class _LevelBarsState extends State<LevelBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < widget.bars; i++)
              Container(
                width: 3,
                height: widget.height *
                    (widget.active
                        ? 0.3 +
                            0.7 *
                                math.sin(_c.value * 2 * math.pi + i * 0.9).abs()
                        : 0.22),
                margin: const EdgeInsets.only(right: 2),
                decoration: BoxDecoration(
                  color: widget.active
                      ? widget.color
                      : widget.color.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
          ],
        ),
      );
}

/// خلية اختيار (أفاتار / سكن / تيشيرت) مع إطار للمختار وقفل
class PickCell extends StatelessWidget {
  final Color bg;
  final bool selected, locked;
  final VoidCallback onTap;
  final Widget Function(double w) builder;
  final Alignment align;
  const PickCell(
      {super.key,
      required this.bg,
      required this.selected,
      required this.locked,
      required this.onTap,
      required this.builder,
      this.align = Alignment.topCenter});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (_, c) => GestureDetector(
        onTap: locked ? null : onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(15),
            border: selected
                ? Border.all(color: dark ? Colors.white70 : inkC, width: 2.5)
                : null,
          ),
          child: Stack(children: [
            Positioned.fill(
                child: Opacity(
                    opacity: locked ? 0.5 : 1,
                    child:
                        Align(alignment: align, child: builder(c.maxWidth)))),
            if (locked)
              Positioned(
                right: 3,
                bottom: 3,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6)),
                  child: const Icon(Icons.lock, size: 11, color: inkC),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// بلاطة شخص في قناة أو غرفة صوتية. اضغط عليها للقايمة (Mute / Contact / Report / Block)
class PeerTile extends StatelessWidget {
  final String name;
  final int avatar, skin, tee;
  final bool speaking, muted;
  final Color? bg;
  final double avatarSize;
  final Widget? avatarPreview;
  final String? sub;
  final void Function(String action)? onMenu;
  const PeerTile(
      {super.key,
      required this.name,
      required this.avatar,
      required this.skin,
      required this.tee,
      this.speaking = false,
      this.muted = false,
      this.bg,
      this.avatarSize = 46,
      this.avatarPreview,
      this.sub,
      this.onMenu});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final content = Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: bg ?? p.card,
        borderRadius: BorderRadius.circular(18),
        border: speaking ? Border.all(color: p.acc, width: 2.5) : null,
      ),
      child: Opacity(
        opacity: muted ? 0.6 : 1,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: bg != null ? inkC : p.tx, fontSize: 11),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            avatarPreview ??
                AvatarTile(
                    avatar: avatar, skin: skin, tee: tee, size: avatarSize),
            const SizedBox(height: 5),
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (muted)
              const Text('Muted', style: TextStyle(fontSize: 9))
            else if (sub != null)
              Text(sub!,
                  style: const TextStyle(fontSize: 9),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            LevelBars(
                active: speaking && !muted, color: p.acc, bars: 4, height: 12),
          ]),
        ),
      ),
    );
    if (onMenu == null) return content;
    return PopupMenuButton<String>(
      tooltip: '',
      onSelected: onMenu,
      itemBuilder: (_) => [
        PopupMenuItem(value: 'mute', child: Text(muted ? 'Unmute' : 'Mute')),
        const PopupMenuItem(value: 'contact', child: Text('Add to contacts')),
        const PopupMenuItem(value: 'report', child: Text('Report')),
        const PopupMenuItem(value: 'block', child: Text('Block')),
      ],
      child: content,
    );
  }
}

/// الميكروفون: اضغط واستمر عشان تتكلم
class MicButton extends StatefulWidget {
  final bool talking;
  final Color color;
  final VoidCallback onDown, onUp;
  final double width;
  const MicButton(
      {super.key,
      required this.talking,
      required this.color,
      required this.onDown,
      required this.onUp,
      this.width = 150});
  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Listener(
      onPointerDown: (_) => widget.onDown(),
      onPointerUp: (_) => widget.onUp(),
      onPointerCancel: (_) => widget.onUp(),
      child: CustomPaint(
        size: Size(widget.width, widget.width * 250 / 170),
        painter: _MicPainter(_c, widget.talking, widget.color, p.mut,
            Color.lerp(p.row, p.mut, 0.5)!),
      ),
    );
  }
}

class _MicPainter extends CustomPainter {
  final Animation<double> anim;
  final bool talking;
  final Color color, metal, idle;
  _MicPainter(this.anim, this.talking, this.color, this.metal, this.idle)
      : super(repaint: anim);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 170);
    const w = 170.0, h = 250.0, cx = 85.0;
    const bodyW = w * 0.56, bodyH = h * 0.54, top = h * 0.04;
    if (talking) {
      for (var i = 0; i < 3; i++) {
        final pr = (anim.value + i / 3) % 1;
        final g = pr * 30;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(
                  cx - bodyW / 2 - g, top - g, bodyW + g * 2, bodyH + g * 2),
              Radius.circular(bodyW / 2 + g)),
          Paint()
            ..color = color.withOpacity((1 - pr) * 0.4)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
    final stroke = Paint()
      ..color = metal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    const arcTop = top + bodyH * 0.45, arcW = bodyW * 1.5, arcH = bodyH * 0.95;
    canvas.drawArc(Rect.fromLTWH(cx - arcW / 2, arcTop, arcW, arcH), 0, math.pi,
        false, stroke);
    canvas.drawLine(
        const Offset(cx, arcTop + arcH), const Offset(cx, h * 0.93), stroke);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - w * 0.22, h * 0.93, w * 0.44, h * 0.05),
          const Radius.circular(8)),
      Paint()..color = metal,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(cx - bodyW / 2, top, bodyW, bodyH),
          const Radius.circular(bodyW / 2)),
      Paint()..color = talking ? color : idle,
    );
    final line = Paint()
      ..color = Colors.black.withOpacity(0.25)
      ..strokeWidth = 2;
    for (var i = 1; i <= 7; i++) {
      final y = top + bodyH * 0.18 + i * (bodyH * 0.64 / 8);
      canvas.drawLine(
          Offset(cx - bodyW * 0.36, y), Offset(cx + bodyW * 0.36, y), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MicPainter o) =>
      o.talking != talking ||
      o.color != color ||
      o.metal != metal ||
      o.idle != idle;
}

/// ON AIR
class OnAirBadge extends StatelessWidget {
  const OnAirBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
            color: const Color(0xFFFF4D4D),
            borderRadius: BorderRadius.circular(8)),
        child: const Text('ON AIR',
            style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6)),
      );
}

Future<void> peerAction(
    BuildContext context, VoiceSession vs, Peer p, String a) async {
  void snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  try {
    switch (a) {
      case 'mute':
        vs.toggleMute(p.id);
        break;
      case 'contact':
        await vs.addContact(p.id);
        snack('${p.name} added to contacts');
        break;
      case 'block':
        await vs.blockUser(p.id);
        snack('${p.name} blocked');
        break;
      case 'report':
        final reason = await showDialog<String>(
          context: context,
          builder: (c) =>
              SimpleDialog(title: Text('Report ${p.name}'), children: [
            for (final r in [
              'Harassment or bullying',
              'Profanity / obscene content',
              'Sexual content',
              'Spam',
              'Other'
            ])
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(c, r), child: Text(r)),
          ]),
        );
        if (reason != null) {
          await vs.report(p.id, reason);
          snack('Report sent. Our team will review it.');
        }
        break;
    }
  } catch (_) {
    snack('Something went wrong');
  }
}
