import 'package:flutter/material.dart';

/// Shadow tokens — layered (2-shadow stacks) for natural depth.
///
/// **§5 cleanup:** dropped open_eats's domain-specific shadow tokens
/// (`chipImgCard`, `menuThumbnail`). Surviving tokens are cross-cutting
/// surface treatments.
class AppShadows extends ThemeExtension<AppShadows> {
  const AppShadows({
    this.none = const [],
    this.sm = const [
      BoxShadow(color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 2)),
    ],
    this.md = const [
      BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 4)),
      BoxShadow(color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 2)),
    ],
    this.lg = const [
      BoxShadow(
        color: Color(0x1F000000),
        blurRadius: 24,
        offset: Offset(0, 12),
      ),
      BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 4)),
    ],
    this.pill = const [
      BoxShadow(color: Color(0x0F000000), blurRadius: 30, offset: Offset(0, 4)),
    ],
    this.navButton = const [
      BoxShadow(color: Color(0x0F000000), blurRadius: 30, offset: Offset(0, 4)),
    ],
    this.navBar = const [
      BoxShadow(color: Color(0x1F000000), blurRadius: 40, offset: Offset(0, 8)),
      BoxShadow(color: Color(0x05000000), blurRadius: 8, offset: Offset(0, 4)),
    ],
    this.avatar = const [
      BoxShadow(color: Color(0x0F000000), blurRadius: 30, offset: Offset(0, 4)),
      BoxShadow(
        color: Color(0x0D969696),
        blurRadius: 15,
        offset: Offset(6, 24),
      ),
    ],
    this.searchField = const [
      BoxShadow(color: Color(0x0A000000), blurRadius: 30, offset: Offset(0, 4)),
    ],
    this.sheetUp = const [
      BoxShadow(
        color: Color(0x26000000),
        blurRadius: 40,
        offset: Offset(0, -12),
      ),
    ],
    this.glassDark = const [
      BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 4)),
    ],
    this.glassLight = const [
      BoxShadow(color: Color(0x1F000000), blurRadius: 20, offset: Offset(0, 4)),
    ],
    this.glassButton = const [
      BoxShadow(color: Color(0x1A000000), blurRadius: 40, offset: Offset(0, 4)),
    ],
  });

  final List<BoxShadow> none;
  final List<BoxShadow> sm;
  final List<BoxShadow> md;
  final List<BoxShadow> lg;
  final List<BoxShadow> pill;
  final List<BoxShadow> navButton;
  final List<BoxShadow> navBar;
  final List<BoxShadow> avatar;
  final List<BoxShadow> searchField;
  final List<BoxShadow> sheetUp;
  final List<BoxShadow> glassDark;
  final List<BoxShadow> glassLight;
  final List<BoxShadow> glassButton;

  @override
  AppShadows copyWith({
    List<BoxShadow>? none,
    List<BoxShadow>? sm,
    List<BoxShadow>? md,
    List<BoxShadow>? lg,
    List<BoxShadow>? pill,
    List<BoxShadow>? navButton,
    List<BoxShadow>? navBar,
    List<BoxShadow>? avatar,
    List<BoxShadow>? searchField,
    List<BoxShadow>? sheetUp,
    List<BoxShadow>? glassDark,
    List<BoxShadow>? glassLight,
    List<BoxShadow>? glassButton,
  }) {
    return AppShadows(
      none: none ?? this.none,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      pill: pill ?? this.pill,
      navButton: navButton ?? this.navButton,
      navBar: navBar ?? this.navBar,
      avatar: avatar ?? this.avatar,
      searchField: searchField ?? this.searchField,
      sheetUp: sheetUp ?? this.sheetUp,
      glassDark: glassDark ?? this.glassDark,
      glassLight: glassLight ?? this.glassLight,
      glassButton: glassButton ?? this.glassButton,
    );
  }

  @override
  AppShadows lerp(AppShadows? other, double t) {
    if (other == null) return this;
    return AppShadows(
      none: BoxShadow.lerpList(none, other.none, t) ?? none,
      sm: BoxShadow.lerpList(sm, other.sm, t) ?? sm,
      md: BoxShadow.lerpList(md, other.md, t) ?? md,
      lg: BoxShadow.lerpList(lg, other.lg, t) ?? lg,
      pill: BoxShadow.lerpList(pill, other.pill, t) ?? pill,
      navButton:
          BoxShadow.lerpList(navButton, other.navButton, t) ?? navButton,
      navBar: BoxShadow.lerpList(navBar, other.navBar, t) ?? navBar,
      avatar: BoxShadow.lerpList(avatar, other.avatar, t) ?? avatar,
      searchField:
          BoxShadow.lerpList(searchField, other.searchField, t) ?? searchField,
      sheetUp: BoxShadow.lerpList(sheetUp, other.sheetUp, t) ?? sheetUp,
      glassDark:
          BoxShadow.lerpList(glassDark, other.glassDark, t) ?? glassDark,
      glassLight:
          BoxShadow.lerpList(glassLight, other.glassLight, t) ?? glassLight,
      glassButton:
          BoxShadow.lerpList(glassButton, other.glassButton, t) ?? glassButton,
    );
  }
}
