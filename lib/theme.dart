import 'package:flutter/material.dart';

const radioGreen = Color(0xFFB8D34B);
const radioAmber = Color(0xFFFFB84D);
const radioRed = Color(0xFFE75B4E);
const radioInk = Color(0xFF101611);
const radioPanel = Color(0xFF1A241C);
const radioPanel2 = Color(0xFF253126);
const radioLine = Color(0xFF3A4A3B);
const radioText = Color(0xFFE8F0D9);
const radioMuted = Color(0xFF9AA895);

// Kept as aliases for existing widgets while the visual system moves to radio.
const lime = radioGreen;
const lilac = Color(0xFF687A52);
const sky = Color(0xFF9FBF8A);
const inkC = radioInk;
const creamC = Color(0xFFE8F0D9);
const sage = Color(0xFF2A382B);
const emerald = Color(0xFF4F8B58);
const coral = radioAmber;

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
      bg: Color(0xFFE7EBDD),
      card: Colors.white,
      row: Color(0xFFD4DEC9),
      tx: radioInk,
      mut: Color(0xFF657164),
      ink: radioInk,
      onInk: radioText,
      acc: radioAmber,
      field: Color(0xFFF7FAF2));
  static const dark = Pal(
      bg: radioInk,
      card: radioPanel,
      row: radioPanel2,
      tx: radioText,
      mut: radioMuted,
      ink: radioPanel2,
      onInk: radioText,
      acc: radioAmber,
      field: Color(0xFF202B22));
  static Pal of(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? dark : light;
}

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  return ThemeData(
      useMaterial3: true,
      brightness: b,
      scaffoldBackgroundColor: p.bg,
      cardColor: p.card,
      dividerColor: p.row,
      colorScheme: ColorScheme.fromSeed(seedColor: radioGreen, brightness: b)
          .copyWith(
              surface: p.bg,
              surfaceContainer: p.card,
              surfaceContainerHighest: p.row,
              primary: radioGreen,
              onPrimary: radioInk,
              secondary: p.acc,
              onSecondary: radioInk,
              outline: radioLine),
      textTheme: ThemeData(brightness: b)
          .textTheme
          .apply(bodyColor: p.tx, displayColor: p.tx),
      appBarTheme: AppBarTheme(
          backgroundColor: p.bg,
          foregroundColor: p.tx,
          elevation: 0,
          scrolledUnderElevation: 0),
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: p.field,
          hintStyle: TextStyle(color: p.mut),
          prefixIconColor: p.mut,
          labelStyle: TextStyle(color: p.mut),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: p.row)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: p.acc, width: 1.5))));
}
