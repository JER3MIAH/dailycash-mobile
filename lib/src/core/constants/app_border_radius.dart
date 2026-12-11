import 'package:material_ui/material_ui.dart';

abstract final class AppRadius {
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 10;
  static const double base = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double pill = 100;

  // ── BorderRadius helpers ──────────────────────────────────────────────────
  static BorderRadius get radiusXs => BorderRadius.circular(xs);
  static BorderRadius get radiusSm => BorderRadius.circular(sm);
  static BorderRadius get radiusMd => BorderRadius.circular(md);
  static BorderRadius get radiusBase => BorderRadius.circular(base);
  static BorderRadius get radiusLg => BorderRadius.circular(lg);
  static BorderRadius get radiusXl => BorderRadius.circular(xl);
  static BorderRadius get radiusXxl => BorderRadius.circular(xxl);
  static BorderRadius get radiusPill => BorderRadius.circular(pill);

  // ── RoundedRectangleBorder helpers ────────────────────────────────────────
  static RoundedRectangleBorder get shapeSm =>
      RoundedRectangleBorder(borderRadius: radiusSm);
  static RoundedRectangleBorder get shapeMd =>
      RoundedRectangleBorder(borderRadius: radiusMd);
  static RoundedRectangleBorder get shapeBase =>
      RoundedRectangleBorder(borderRadius: radiusBase);
  static RoundedRectangleBorder get shapeLg =>
      RoundedRectangleBorder(borderRadius: radiusLg);
  static RoundedRectangleBorder get shapeXl =>
      RoundedRectangleBorder(borderRadius: radiusXl);
  static RoundedRectangleBorder get shapePill =>
      RoundedRectangleBorder(borderRadius: radiusPill);
}
