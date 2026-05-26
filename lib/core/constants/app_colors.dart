import 'package:flutter/material.dart';

/// SkillNet Design System — Color Palette
/// Theme: Dark mode first · Black · Charcoal · Neon Green · Glassmorphism
abstract final class AppColors {
  // ── Brand Core ────────────────────────────────────────────────
  static const Color primary = Color(0xFF00FF87);        // Neon green
  static const Color primaryDim = Color(0xFF00CC6A);     // Dimmed neon green
  static const Color primaryGlow = Color(0x4D00FF87);    // 30% opacity glow
  static const Color primarySurface = Color(0x1A00FF87); // 10% tint surface

  // ── Backgrounds ───────────────────────────────────────────────
  static const Color bgBase = Color(0xFF080C0E);         // True black
  static const Color bgSurface = Color(0xFF0F1419);      // Card bg
  static const Color bgElevated = Color(0xFF161D24);     // Elevated card
  static const Color bgHighest = Color(0xFF1E2832);      // Highest elevation

  // ── Charcoal Scale ────────────────────────────────────────────
  static const Color charcoal50 = Color(0xFF2A3441);
  static const Color charcoal40 = Color(0xFF3D4E5C);
  static const Color charcoal30 = Color(0xFF536070);
  static const Color charcoal20 = Color(0xFF7A8A96);
  static const Color charcoal10 = Color(0xFFA8B5BD);

  // ── Text ──────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF0F4F7);
  static const Color textSecondary = Color(0xFFB0BEC5);
  static const Color textTertiary = Color(0xFF7A8A96);
  static const Color textDisabled = Color(0xFF4A5568);
  static const Color textInverse = Color(0xFF080C0E);

  // ── Semantic ──────────────────────────────────────────────────
  static const Color success = Color(0xFF00E676);
  static const Color successSurface = Color(0x1A00E676);
  static const Color warning = Color(0xFFFFD600);
  static const Color warningSurface = Color(0x1AFFD600);
  static const Color error = Color(0xFFFF4B6E);
  static const Color errorSurface = Color(0x1AFF4B6E);
  static const Color info = Color(0xFF29B6F6);
  static const Color infoSurface = Color(0x1A29B6F6);

  // ── Borders ───────────────────────────────────────────────────
  static const Color borderDefault = Color(0xFF1E2832);
  static const Color borderSubtle = Color(0xFF131B22);
  static const Color borderFocus = Color(0xFF00FF87);
  static const Color borderError = Color(0xFFFF4B6E);

  // ── Glassmorphism ─────────────────────────────────────────────
  static const Color glassWhite = Color(0x0DFFFFFF);     // 5% white
  static const Color glassBorder = Color(0x1AFFFFFF);    // 10% white border
  static const Color glassPrimary = Color(0x1A00FF87);   // 10% neon green

  // ── Role / Account Type Colors ────────────────────────────────
  static const Color roleCustomer = Color(0xFF29B6F6);   // Blue
  static const Color roleBusiness = Color(0xFFAB47BC);   // Purple
  static const Color roleDigital = Color(0xFF00FF87);    // Neon green
  static const Color roleService = Color(0xFFFFB300);    // Amber

  // ── Verification Badges ───────────────────────────────────────
  static const Color verifiedBasic = Color(0xFF29B6F6);
  static const Color verifiedIdentity = Color(0xFF00E676);
  static const Color verifiedPremium = Color(0xFFFFD600);

  // ── Star Rating ───────────────────────────────────────────────
  static const Color starFilled = Color(0xFFFFD600);
  static const Color starEmpty = Color(0xFF2A3441);

  // ── Gradients ─────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00FF87), Color(0xFF00CC6A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFF080C0E), Color(0xFF0F1419)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF0F1419), Color(0xFF161D24)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x1AFFFFFF), Color(0x0DFFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const RadialGradient glowGradient = RadialGradient(
    colors: [Color(0x4D00FF87), Color(0x0000FF87)],
    radius: 1.0,
  );
}
