import 'package:flutter/material.dart';

/// Design tokens shared by the whole UI.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppRadius {
  const AppRadius._();

  static const double md = 12;
  static const double lg = 20;
  static const double pill = 999;
}

class AppMotion {
  const AppMotion._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Curve curve = Curves.easeOutCubic;
}

class AppColors {
  const AppColors._();

  static const Color accent = Color(0xFF2F7BF6);

  static const Color lightBackground = Color(0xFFFBFBFC);
  static const Color darkBackground = Color(0xFF101114);
}

class AppLayout {
  const AppLayout._();

  /// Widest the editor text column grows on large screens.
  static const double editorMaxWidth = 760;
  static const double compactWidth = 600;
}
