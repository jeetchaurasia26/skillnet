/// Input validators used across forms throughout the app.
abstract final class AppValidators {
  // ── Phone ──────────────────────────────────────────────────────
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required.';
    // Strip spaces/dashes/parens
    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    // Must be 10-15 digits (international)
    if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(cleaned)) {
      return 'Enter a valid phone number.';
    }
    return null;
  }

  // ── Email ──────────────────────────────────────────────────────
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required.';
    if (!RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$')
        .hasMatch(value.trim())) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  // ── Password ───────────────────────────────────────────────────
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required.';
    if (value.length < 8) return 'Password must be at least 8 characters.';
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Include at least one uppercase letter.';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Include at least one number.';
    }
    return null;
  }

  // ── OTP ────────────────────────────────────────────────────────
  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) return 'OTP is required.';
    if (value.length != 6 || !RegExp(r'^[0-9]{6}$').hasMatch(value)) {
      return 'Enter the 6-digit code.';
    }
    return null;
  }

  // ── Name ───────────────────────────────────────────────────────
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required.';
    if (value.trim().length < 2) return 'Name must be at least 2 characters.';
    if (value.trim().length > 100) return 'Name is too long.';
    return null;
  }

  // ── Required ───────────────────────────────────────────────────
  static String? validateRequired(String? value, [String field = 'This field']) {
    if (value == null || value.trim().isEmpty) return '$field is required.';
    return null;
  }

  // ── URL ────────────────────────────────────────────────────────
  static String? validateUrl(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    if (!RegExp(r'^https?://').hasMatch(value.trim())) {
      return 'Enter a valid URL starting with http:// or https://';
    }
    return null;
  }

  // ── Budget ─────────────────────────────────────────────────────
  static String? validateBudget(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    final num? amount = num.tryParse(value.trim());
    if (amount == null || amount < 0) return 'Enter a valid amount.';
    if (amount > 100000000) return 'Amount is too large.';
    return null;
  }

  // ── Contact sharing detection ──────────────────────────────────
  /// Returns true if the text contains contact information that should be blocked.
  static bool containsContactInfo(String text) {
    // Phone numbers (various formats)
    if (RegExp(r'(\+?[\d\s\-\(\)]{8,15})').hasMatch(text)) {
      // More specific: 10+ digit sequences
      if (RegExp(r'\b\d{10,}\b').hasMatch(text.replaceAll(RegExp(r'[\s\-\(\)]'), ''))) {
        return true;
      }
    }
    // Email patterns
    if (RegExp(r'[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}').hasMatch(text)) {
      return true;
    }
    // WhatsApp / Telegram links
    if (RegExp(r'(wa\.me|whatsapp\.com|t\.me|telegram\.me)', caseSensitive: false).hasMatch(text)) {
      return true;
    }
    // Social handles with common platform keywords
    if (RegExp(r'(instagram|facebook|twitter|linkedin|snapchat)\.com', caseSensitive: false)
        .hasMatch(text)) {
      return true;
    }
    return false;
  }

  // ── Aadhaar number ─────────────────────────────────────────────
  static String? validateAadhaar(String? value) {
    if (value == null || value.trim().isEmpty) return 'Aadhaar number is required.';
    final cleaned = value.replaceAll(' ', '');
    if (!RegExp(r'^\d{12}$').hasMatch(cleaned)) {
      return 'Enter a valid 12-digit Aadhaar number.';
    }
    return null;
  }
}
