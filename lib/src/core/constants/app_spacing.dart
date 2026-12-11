import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  // ── Page padding ──────────────────────────────────────────────────────────
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: base);
  static const EdgeInsets pageHorizontal =
      EdgeInsets.symmetric(horizontal: base);
  static const EdgeInsets pagePaddingAll = EdgeInsets.all(base);

  // ── Card padding ──────────────────────────────────────────────────────────
  static const EdgeInsets cardPadding = EdgeInsets.all(base);
  static const EdgeInsets cardPaddingLg = EdgeInsets.all(xl);
  static const EdgeInsets cardPaddingHorizontal =
      EdgeInsets.symmetric(horizontal: base, vertical: md);

  // ── List tile padding ─────────────────────────────────────────────────────
  static const EdgeInsets listTilePadding =
      EdgeInsets.symmetric(horizontal: base, vertical: md);

  // ── Input padding ─────────────────────────────────────────────────────────
  static const EdgeInsets inputPadding =
      EdgeInsets.symmetric(horizontal: base, vertical: md);

  // ── Button padding ────────────────────────────────────────────────────────
  static const EdgeInsets buttonPadding =
      EdgeInsets.symmetric(horizontal: xl, vertical: md);

  // ── SizedBox shortcuts ────────────────────────────────────────────────────
  static const Widget gapXs = SizedBox(height: xs);
  static const Widget gapSm = SizedBox(height: sm);
  static const Widget gapMd = SizedBox(height: md);
  static const Widget gapBase = SizedBox(height: base);
  static const Widget gapLg = SizedBox(height: lg);
  static const Widget gapXl = SizedBox(height: xl);
  static const Widget gapXxl = SizedBox(height: xxl);

  static const Widget hGapXs = SizedBox(width: xs);
  static const Widget hGapSm = SizedBox(width: sm);
  static const Widget hGapMd = SizedBox(width: md);
  static const Widget hGapBase = SizedBox(width: base);
  static const Widget hGapLg = SizedBox(width: lg);
  static const Widget hGapXl = SizedBox(width: xl);
}
