import 'package:flutter/material.dart';

import 'package:pave/config/brands/active_brand.dart';

/// Cross-cutting semantic colors derived from the active brand profile.
///
/// **Layering:**
///   - `BrandProfile` (`lib/config/brands/`) — brand-swap point.
///   - `ConstantColors` (this file) — semantic + scale colors.
///   - `AppColors` ThemeExtension — light/dark variants assembled from these.
///
/// Domain-specific colors (e.g., per-feature accents) belong in feature
/// dimens / feature color files, NOT here.
class ConstantColors {
  ConstantColors._();

  // === BRAND ALIASES ===
  static Color get primary => activeBrand.primary;
  static Color get primaryDark => activeBrand.primaryDark;
  static Color get primaryLight => activeBrand.primaryLight;
  static Color get primaryLighter => activeBrand.primaryLighter;

  // === CLICKHOUSE PALETTE (dark-only product theme) ===
  // Canonical hex from the design spec. Semantic roles are assembled in
  // `AppColors.dark`; widgets read those, not these raw values.
  static const Color neonVolt = Color(0xFFFAFF69); // signature accent
  static const Color paleYellow = Color(0xFFF4F692); // active/pressed
  static const Color forestGreen = Color(0xFF166534); // secondary CTA
  static const Color darkForest = Color(0xFF14572F); // secondary border
  static const Color borderOlive = Color(0xFF4F5100); // ghost border
  static const Color chBlack = Color(0xFF000000); // page canvas
  static const Color chNearBlack = Color(0xFF141414); // sections / button bg
  static const Color chElevated = Color(0xFF1A1A1A); // card fill
  static const Color chHoverGray = Color(0xFF3A3A3A); // hover bg
  static const Color chCharcoal = Color(0xFF414141); // border base
  static const Color chCharcoal80 = Color(0xCC414141); // border @ 80%
  static const Color chDeepCharcoal = Color(0xFF343434); // subtle divider
  static const Color chSilver = Color(0xFFA0A0A0); // secondary text
  static const Color chMidGray = Color(0xFF585858); // muted/disabled text

  // === SURFACES ===
  static Color get surfaceLight => activeBrand.white;
  static const Color surfaceDark = chBlack;
  static const Color surfaceSubtle = chNearBlack;
  static Color get surfaceContainer => activeBrand.white;
  static Color get surfaceElevated => activeBrand.white;

  // === TEXT ===
  static const Color textPrimary = Color(0xFF020617); // Slate/950 (light only)
  static const Color textSecondary = Color(0xFF475569); // Slate/600 (light only)
  static const Color textMuted = chSilver; // dark secondary/caption text
  static Color get textOnPrimary => activeBrand.white;
  static Color get textOnDark => activeBrand.white;

  // === SLATE SCALE ===
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate950 = Color(0xFF020617);

  // === GREY SCALE ===
  static const Color grey50 = Color(0xFFF9FAFB);
  static const Color grey100 = Color(0xFFF3F4F6);
  static const Color grey200 = Color(0xFFE5E7EB);
  static const Color grey300 = Color(0xFFD1D5DB);
  static const Color grey400 = Color(0xFF9CA3AF);
  static const Color grey500 = Color(0xFF6B7280);
  static const Color grey700 = Color(0xFF374151);

  // === GREEN SCALE ===
  static const Color green300 = Color(0xFF86EFAC);
  static const Color green500 = Color(0xFF22C55E);
  static const Color green600 = Color(0xFF16A34A);

  // === BORDERS ===
  static const Color borderDefault = Color(0xFFDBEAFE); // Blue/100
  static const Color borderMuted = Color(0xFFE2E8F0); // Slate/200
  static Color get borderFocus => activeBrand.primary;

  // === STATES ===
  static const Color error = Color(0xFFDC2626); // Red/600
  static const Color success = Color(0xFF16A34A); // Green/600
  static const Color warning = Color(0xFFEAB308); // Yellow/500
  static const Color info = Color(0xFF94A3B8); // Slate/400
  static const Color disabled = Color(0xFFEDEFF2);

  // === GLASS / BLUR (cross-cutting glassmorphism surface treatments) ===
  /// Dark glass — black @ 40%, paired with light text.
  static const Color glassDark = Color(0x66000000);

  /// Light glass — white @ 24%, paired with dark text.
  static const Color glassLight = Color(0x3DFFFFFF);

  /// Drop shadow for dark glass surfaces.
  static const Color glassDarkShadow = Color(0x14000000);

  /// Drop shadow for light glass surfaces.
  static const Color glassLightShadow = Color(0x1F000000);
}
