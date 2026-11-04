import 'package:flutter/material.dart';

/// 對齊 React Native 版 UI-002 色票。
abstract final class MoniColors {
  static const ink = Color(0xFF111214);
  static const muted = Color(0xFF747980);
  static const faint = Color(0xFFA4A9B0);
  static const line = Color(0xFFE8E9EB);
  static const soft = Color(0xFFF6F6F4);
  static const track = Color(0xFFE3E5E8);
  static const mint = Color(0xFF27C99A);
  static const mintSoft = Color(0xFFE1F8F0);
  static const mintText = Color(0xFF168766);
  static const blue = Color(0xFF4B8EFF);
  static const blueSoft = Color(0xFFEAF1FF);
  static const yellow = Color(0xFFFFD95A);
  static const yellowSoft = Color(0xFFFFF7D2);
  static const yellowText = Color(0xFF8A762E);
  static const coral = Color(0xFFFF785F);
  static const coralSoft = Color(0xFFFFF0EC);
  static const violet = Color(0xFF8F6CF6);
  static const violetSoft = Color(0xFFF1ECFF);
  static const violetText = Color(0xFF67539C);
  static const pink = Color(0xFFF1C5EE);
  static const peach = Color(0xFFFFB9AE);
  static const ice = Color(0xFFC6D8F5);
  static const map = Color(0xFFEEF2EC);
  static const mapLabel = Color(0xFF8D9C8A);
  static const danger = Color(0xFFEE6C66);
}

const kPageTitle = TextStyle(
  fontSize: 28,
  fontWeight: FontWeight.w800,
  color: MoniColors.ink,
  letterSpacing: -0.8,
);

const kEyebrow = TextStyle(
  color: MoniColors.muted,
  fontSize: 12,
  fontWeight: FontWeight.w600,
);

const kItemTitle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w700,
  color: MoniColors.ink,
);

const kSmall = TextStyle(fontSize: 11, color: MoniColors.muted);

const kGroup = TextStyle(
  fontSize: 9,
  color: MoniColors.faint,
  letterSpacing: 1.1,
  fontWeight: FontWeight.w800,
);
