import 'package:flutter/painting.dart';

/// Approved MVP brand palette. Use [MvpTokens] in widgets, not these directly.
abstract final class MvpBrand {
  static const midnightNavy = Color(0xFF102A43);
  static const medicalTeal = Color(0xFF148C80);
  static const softMint = Color(0xFF9EDCD0);
  static const creamGold = Color(0xFFE5D4B8);
  static const clinicalWhite = Color(0xFFFFFFFF);
  static const coolGray = Color(0xFFF4F7F9);

  /// Darker teal for text and filled controls on light surfaces.
  /// Medical Teal on white is 4.12:1, below WCAG AA for normal text;
  /// this shade is 5.49:1. See DECISIONS.md (D-007).
  static const tealStrong = Color(0xFF0F766C);

  /// Dark-mode background, one step below Midnight Navy so surfaces can sit on it.
  static const navyDeep = Color(0xFF0B1E30);
  static const navyRaised = Color(0xFF183A5A);
}
