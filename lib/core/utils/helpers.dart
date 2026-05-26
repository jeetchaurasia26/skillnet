import 'package:flutter/material.dart';

/// Miscellaneous helper utilities
abstract final class AppHelpers {
  // ── WhatsApp deep link ────────────────────────────────────────
  /// Build a wa.me URL for a provider (uses platform-level intent — no API needed)
  static Uri buildWhatsAppUri(String phone, {String? message}) {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    final encoded = message != null ? Uri.encodeComponent(message) : '';
    return Uri.parse('https://wa.me/$cleaned${encoded.isNotEmpty ? '?text=$encoded' : ''}');
  }

  // ── Phone number formatting ───────────────────────────────────
  static String formatPhoneForFirebase(String phone, String dialCode) {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleaned.startsWith('+')) return cleaned;
    final code = dialCode.startsWith('+') ? dialCode : '+$dialCode';
    return '$code$cleaned';
  }

  // ── File size formatting ──────────────────────────────────────
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }

  // ── Distance helpers ──────────────────────────────────────────
  static String formatDistance(double km) {
    if (km < 1.0) return '${(km * 1000).toInt()}m away';
    return '${km.toStringAsFixed(1)}km away';
  }

  // ── Account type label ────────────────────────────────────────
  static String accountTypeLabel(String accountType) {
    switch (accountType) {
      case 'business':
        return 'Business';
      case 'customer':
        return 'Customer';
      case 'digital_skill':
        return 'Digital Skill';
      case 'service_provider':
        return 'Service Provider';
      default:
        return accountType;
    }
  }

  // ── Urgency label ─────────────────────────────────────────────
  static String urgencyLabel(String urgency) {
    switch (urgency) {
      case 'urgent':
        return '🔴 Urgent';
      case 'within_3_days':
        return '🟠 Within 3 days';
      case 'within_week':
        return '🟡 Within a week';
      default:
        return '🟢 Flexible';
    }
  }

  // ── Budget display ────────────────────────────────────────────
  static String formatBudgetRange(double? min, double? max, {String currency = 'INR'}) {
    final symbol = currency == 'INR' ? '₹' : currency;
    if (min == null && max == null) return 'Budget: Negotiable';
    if (min == null) return 'Up to $symbol${_compactNum(max!)}';
    if (max == null) return 'From $symbol${_compactNum(min)}';
    return '$symbol${_compactNum(min)} – $symbol${_compactNum(max)}';
  }

  static String _compactNum(double n) {
    if (n >= 10000000) return '${(n / 10000000).toStringAsFixed(1)}Cr';
    if (n >= 100000) return '${(n / 100000).toStringAsFixed(1)}L';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toStringAsFixed(0);
  }

  // ── Dialog helpers ────────────────────────────────────────────
  static Future<bool?> showConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }

  // ── Safe async call ───────────────────────────────────────────
  /// Executes [action] safely, calling [onError] on exception.
  static Future<T?> safeCall<T>(
    Future<T> Function() action, {
    void Function(Object error)? onError,
  }) async {
    try {
      return await action();
    } catch (e) {
      onError?.call(e);
      return null;
    }
  }
}
