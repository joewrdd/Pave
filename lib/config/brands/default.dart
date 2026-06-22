import 'package:flutter/material.dart';

import 'brand_profile.dart';

/// Default brand profile.
///
/// Override colors here OR add a new brand file
/// (`lib/config/brands/<brand>.dart`) and register it in `active_brand.dart`.
/// **Pave — ClickHouse design DNA.**
/// Neon-volt acid yellow-green on obsidian black, forest-green secondary CTA.
/// The `primary*` ramp is intentionally NOT a single-hue tint scale: it carries
/// the four load-bearing brand colors so the whole token system can derive from
/// this one profile. See `AppColors.dark` for how each maps to a semantic role.
const BrandProfile defaultBrand = BrandProfile(
  name: 'default',
  fontFamily: 'Inter',
  primary: Color(0xFFFAFF69), // Neon Volt — the sole chromatic accent
  primaryDark: Color(0xFFF4F692), // Pale Yellow — active/pressed text state
  primaryLight: Color(0xFF166534), // Forest Green — secondary CTA
  primaryLighter: Color(0xFF14572F), // Dark Forest — secondary borders
  black: Color(0xFF000000), // Pure black canvas
  white: Color(0xFFFFFFFF), // Pure white text
);
