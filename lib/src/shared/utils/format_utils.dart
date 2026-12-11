import 'package:intl/intl.dart';

abstract final class FormatUtils {
  static final _nairaFormatter = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 2,
  );

  static final _compactFormatter = NumberFormat.compact(locale: 'en');

  // ── Currency ──────────────────────────────────────────────────────────────

  /// Formats kobo (smallest NGN unit) to a Naira display string.
  /// e.g. 150000 kobo → ₦1,500.00
  static String formatNaira(int amountKobo) {
    return _nairaFormatter.format(amountKobo / 100);
  }

  /// Formats a Naira value (not kobo) directly.
  static String formatNairaFromDouble(double amount) {
    return _nairaFormatter.format(amount);
  }

  /// Compact format: 1500000 kobo → ₦15k
  static String formatNairaCompact(int amountKobo) {
    final naira = amountKobo / 100;
    return '₦${_compactFormatter.format(naira)}';
  }

  // ── Date & time ───────────────────────────────────────────────────────────

  static String formatDate(DateTime date) =>
      DateFormat('d MMM yyyy').format(date);

  static String formatDateShort(DateTime date) =>
      DateFormat('d MMM').format(date);

  static String formatDateTime(DateTime date) =>
      DateFormat('d MMM yyyy, h:mm a').format(date);

  static String formatTime(DateTime date) =>
      DateFormat('h:mm a').format(date);

  static String formatMonthYear(DateTime date) =>
      DateFormat('MMMM yyyy').format(date);

  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;

    return switch (diff) {
      0 => 'Today',
      1 => 'Yesterday',
      _ when diff < 7 => '${diff}d ago',
      _ when diff < 30 => '${(diff / 7).floor()}w ago',
      _ => formatDate(date),
    };
  }

  // ── String helpers ────────────────────────────────────────────────────────

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength - 1)}…';
  }

  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  static String titleCase(String text) =>
      text.split(' ').map(capitalize).join(' ');

  // ── Numbers ───────────────────────────────────────────────────────────────

  static String formatNumber(num value) =>
      NumberFormat('#,##0', 'en').format(value);

  static String formatPercent(double value, {int decimals = 1}) =>
      '${value.toStringAsFixed(decimals)}%';
}
