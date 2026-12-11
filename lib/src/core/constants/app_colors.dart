import 'package:material_ui/material_ui.dart';

// Convenience extension — use context.cs.* for all adaptive/surface colors.
extension BuildContextColorX on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

abstract final class AppColors {
  // ── Brand ─────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF1A6B4A);
  static const Color primaryLight = Color(0xFF22916A);
  static const Color primaryDark = Color(0xFF104D35);
  static const Color primarySurface = Color(0xFFD1FAE5);
  static const Color primaryContainer = Color(0xFFE8F5EE);

  // ── Semantic — financial ───────────────────────────────────────────────────
  static const Color income = Color(0xFF059669); // cash in
  static const Color expense = Color(0xFFDC2626); // cash out
  static const Color debt = Color(0xFFF59E0B); // outstanding debt
  static const Color debtCleared = Color(0xFF6B7280);

  // ── Accent ────────────────────────────────────────────────────────────────
  static const Color accent = Color(0xFFF59E0B);
  static const Color accentSurface = Color(0xFFFEF3C7);

  // ── Status ────────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF059669);
  static const Color successSurface = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSurface = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFDC2626);
  static const Color errorSurface = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF2563EB);
  static const Color infoSurface = Color(0xFFDBEAFE);

  // ── Background & surface ──────────────────────────────────────────────────
  static const Color background = Color(0xFFF3F6F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF8FAF9);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // ── Text ──────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint = Color(0xFF94A3B8);
  static const Color textDisabled = Color(0xFFCBD5E1);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnDark = Color(0xFFFFFFFF);

  // ── Border & divider ──────────────────────────────────────────────────────
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderFocused = Color(0xFF1A6B4A);
  static const Color divider = Color(0xFFF1F5F9);

  // ── Dark theme surfaces ───────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0A0F0D);
  static const Color darkSurface = Color(0xFF141A17);
  static const Color darkCard = Color(0xFF1C2520);
  static const Color darkBorder = Color(0xFF2D3A34);
  static const Color darkTextPrimary = Color(0xFFF1F5F3);
  static const Color darkTextSecondary = Color(0xFF8FA89E);

  // ── Gradients ─────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient incomeGradient = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient expenseGradient = LinearGradient(
    colors: [Color(0xFFDC2626), Color(0xFFEF4444)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A6B4A), Color(0xFF104D35)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Shadows ───────────────────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withAlpha(13),
          blurRadius: 12,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get elevatedShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withAlpha(20),
          blurRadius: 24,
          offset: const Offset(0, 4),
        ),
      ];
}
