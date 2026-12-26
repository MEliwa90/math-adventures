import 'package:flutter/material.dart';

class Palette {
  static const sky = Color(0xFF1689E8);
  static const skyDeep = Color(0xFF0D67B8);
  static const skyTop = Color(0xFFBFE7FB);
  static const skyMid = Color(0xFFE9F7FF);
  static const yellow = Color(0xFFFFC928);
  static const yellowDeep = Color(0xFFE0A000);
  static const mint = Color(0xFF35C6A1);
  static const mintDeep = Color(0xFF1B9A79);
  static const coral = Color(0xFFFF765E);
  static const coralDeep = Color(0xFFDD4E36);
  static const navy = Color(0xFF17324D);
  static const cream = Color(0xFFFFF8E8);
  static const creamDeep = Color(0xFFF6E7C8);
  static const wood = Color(0xFFC08A5C);
  static const woodDark = Color(0xFF8A5A34);
  static const woodLight = Color(0xFFDCAE7C);
  static const grass = Color(0xFF7CC94B);
  static const grassDark = Color(0xFF4E9B34);
  static const grey = Color(0xFF9BA8B4);
  static const greyLight = Color(0xFFE7EDF2);
  static const tomato = Color(0xFFF05A3C);
}

TextStyle ts({
  double size = 18,
  FontWeight weight = FontWeight.w700,
  Color color = Palette.navy,
  double height = 1.35,
}) {
  return TextStyle(
    fontFamily: 'Cairo',
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}
