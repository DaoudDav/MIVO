import 'package:flutter/material.dart';

const lime = Color(0xFFD7F25C);
const lilac = Color(0xFFCDB8FF);
const sky = Color(0xFFA8D8FF);
const inkC = Color(0xFF1B1B1B);
const creamC = Color(0xFFF4EFE6);

/// ألوان Bento (فاتح وداكن)
class Pal {
  final Color bg, card, row, tx, mut, ink, onInk, acc, field;
  const Pal({required this.bg, required this.card, required this.row, required this.tx, required this.mut,
      required this.ink, required this.onInk, required this.acc, required this.field});

  static const light = Pal(
    bg: Color(0xFFF4EFE6), card: Colors.white, row: Color(0xFFF4EFE6), tx: Color(0xFF1B1B1B),
    mut: Color(0xFF77736A), ink: Color(0xFF1B1B1B), onInk: Color(0xFFF4EFE6), acc: Color(0xFFFF5A3C), field: Colors.white,
  );
  static const dark = Pal(
    bg: Color(0xFF121214), card: Color(0xFF1F1F23), row: Color(0xFF26262B), tx: Color(0xFFEDEDED),
    mut: Color(0xFF9A9AA2), ink: Color(0xFF2E2E35), onInk: Color(0xFFEDEDED), acc: Color(0xFFFF6A4D), field: Color(0xFF1F1F23),
  );

  static Pal of(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? dark : light;
}

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: p.acc, brightness: b).copyWith(surface: p.bg, primary: p.acc),
    textTheme: ThemeData(brightness: b).textTheme.apply(bodyColor: p.tx, displayColor: p.tx),
    appBarTheme: AppBarTheme(backgroundColor: p.bg, foregroundColor: p.tx, elevation: 0, scrolledUnderElevation: 0),
    dividerColor: p.row,
  );
}
