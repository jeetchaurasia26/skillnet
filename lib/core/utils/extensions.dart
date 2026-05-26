import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';

// ── String Extensions ─────────────────────────────────────────────────────────
extension StringExtensions on String {
  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';

  String get titleCase => split(' ').map((w) => w.capitalize).join(' ');

  String get initials {
    final parts = trim().split(' ').where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  bool get isValidEmail =>
      RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$')
          .hasMatch(trim());

  bool get isValidPhone =>
      RegExp(r'^\+?[0-9]{10,15}$')
          .hasMatch(replaceAll(RegExp(r'[\s\-\(\)]'), ''));

  String truncate(int maxLength, {String ellipsis = '…'}) =>
      length <= maxLength ? this : '${substring(0, maxLength)}$ellipsis';

  String get rupee => '₹$this';

  /// Masks phone: +91 98765 43210 → +91 *****43210
  String get maskedPhone {
    if (length < 4) return this;
    return '${substring(0, length - 4)}****';
  }
}

extension NullableStringExtensions on String? {
  bool get isNullOrEmpty => this == null || this!.isEmpty;
  String get orEmpty => this ?? '';
}

// ── DateTime Extensions ───────────────────────────────────────────────────────
extension DateTimeExtensions on DateTime {
  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(this);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('dd MMM yyyy').format(this);
  }

  String get chatTimestamp {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(year, month, day);
    if (date == today) return DateFormat('hh:mm a').format(this);
    if (date == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return DateFormat('dd/MM/yy').format(this);
  }

  String get formattedDate => DateFormat('dd MMM yyyy').format(this);
  String get formattedDateTime => DateFormat('dd MMM yyyy, hh:mm a').format(this);
  String get formattedTime => DateFormat('hh:mm a').format(this);

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isPast => isBefore(DateTime.now());
  bool get isFuture => isAfter(DateTime.now());
}

// ── num / Currency Extensions ─────────────────────────────────────────────────
extension NumExtensions on num {
  /// Format as Indian currency: ₹1,00,000
  String get inr {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    return formatter.format(this);
  }

  String get compact {
    if (this >= 10000000) return '${(this / 10000000).toStringAsFixed(1)}Cr';
    if (this >= 100000) return '${(this / 100000).toStringAsFixed(1)}L';
    if (this >= 1000) return '${(this / 1000).toStringAsFixed(1)}K';
    return toString();
  }

  /// Distance in km, formatted
  String get distanceLabel {
    if (this < 1) return '${(this * 1000).toStringAsFixed(0)}m';
    return '${toStringAsFixed(1)}km';
  }
}

// ── Context Extensions ────────────────────────────────────────────────────────
extension ContextExtensions on BuildContext {
  // Sizing
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  bool get isTablet => screenWidth >= 600;
  bool get isDesktop => screenWidth >= 1024;

  // Theme
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  // Navigation
  void pop([dynamic result]) => Navigator.of(this).pop(result);

  // Snackbars
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void showErrorSnackBar(String message) => showSnackBar(message, isError: true);

  // Bottom sheet helper
  Future<T?> showAppBottomSheet<T>(Widget child, {bool isScrollable = false}) {
    return showModalBottomSheet<T>(
      context: this,
      isScrollControlled: isScrollable,
      backgroundColor: AppColors.bgElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => child,
    );
  }
}

// ── List Extensions ───────────────────────────────────────────────────────────
extension ListExtensions<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
  T? get lastOrNull => isEmpty ? null : last;

  List<T> get withoutDuplicates => toSet().toList();
}

// ── Color Extensions ──────────────────────────────────────────────────────────
extension ColorExtensions on Color {
  Color withOpacityValue(double opacity) => withOpacity(opacity);

  /// Darken a color by [amount] (0.0 - 1.0)
  Color darken(double amount) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  /// Lighten a color by [amount] (0.0 - 1.0)
  Color lighten(double amount) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}
