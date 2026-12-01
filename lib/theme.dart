import 'package:flutter/material.dart';

const lime = Color(0xFFD8F36A);
const lilac = Color(0xFFCDB8FF);
const sky = Color(0xFFA8D8FF);
const inkC = Color(0xFF17352D);
const creamC = Color(0xFFF5F1E8);
const sage = Color(0xFFDCE9D9);
const emerald = Color(0xFF1F6B53);
const coral = Color(0xFFF06A4F);

class Pal {
  final Color bg, card, row, tx, mut, ink, onInk, acc, field;
  const Pal(
      {required this.bg,
      required this.card,
      required this.row,
      required this.tx,
      required this.mut,
      required this.ink,
      required this.onInk,
      required this.acc,
      required this.field});
  static const light = Pal(
      bg: creamC,
      card: Colors.white,
      row: sage,
      tx: Color(0xFF17352D),
      mut: Color(0xFF718078),
      ink: inkC,
      onInk: creamC,
      acc: coral,
      field: Colors.white);
  static const dark = Pal(
      bg: Color(0xFF101A16),
      card: Color(0xFF1A2822),
      row: Color(0xFF24372E),
      tx: Color(0xFFEAF2E8),
      mut: Color(0xFFA5B4AA),
      ink: Color(0xFF20382D),
      onInk: Color(0xFFEAF2E8),
      acc: Color(0xFFFF8064),
      field: Color(0xFF1A2822));
  static Pal of(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? dark : light;
}

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  return ThemeData(
      useMaterial3: true,
      brightness: b,
      scaffoldBackgroundColor: p.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: emerald, brightness: b)
          .copyWith(surface: p.bg, primary: emerald, secondary: p.acc),
      textTheme: ThemeData(brightness: b)
          .textTheme
          .apply(bodyColor: p.tx, displayColor: p.tx),
      appBarTheme: AppBarTheme(
          backgroundColor: p.bg,
          foregroundColor: p.tx,
          elevation: 0,
          scrolledUnderElevation: 0),
      dividerColor: p.row,
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: p.field,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none)));
}
