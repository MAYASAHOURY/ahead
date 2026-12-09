import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Brand seed for the Material 3 colour scheme. The only raw colour in the app:
/// every other colour is derived from it through [ColorScheme.fromSeed].
const Color kAheadSeedColor = Color(0xFF2F5DA8);

/// Font family bundled in `assets/fonts/heebo/` (SIL OFL 1.1).
const String kAheadFontFamily = 'Heebo';

/// 'wght' axis value used for FontWeight.w400 text. Heebo Regular is light,
/// so body text renders slightly heavier (450) for legibility.
const double kRegularWeightAxis = 450;

/// Design tokens (spacing, radii, sizes) exposed through the theme.
///
/// Widgets read them with `context.tokens` (or
/// `Theme.of(context).extension<AheadTokens>()`), never with literals.
@immutable
class AheadTokens extends ThemeExtension<AheadTokens> {
  const AheadTokens({
    this.spaceXs = 4,
    this.spaceSm = 8,
    this.spaceMd = 16,
    this.spaceLg = 24,
    this.spaceXl = 32,
    this.radiusSm = 8,
    this.radiusMd = 12,
    this.radiusLg = 16,
    this.minTapTarget = 48,
    this.iconSizeLg = 48,
  });

  final double spaceXs;
  final double spaceSm;
  final double spaceMd;
  final double spaceLg;
  final double spaceXl;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;

  /// Minimum interactive size in dp (NFR-8: buttons ≥ 48×48).
  final double minTapTarget;

  /// Size of illustrative icons in empty/error states.
  final double iconSizeLg;

  @override
  AheadTokens copyWith({
    double? spaceXs,
    double? spaceSm,
    double? spaceMd,
    double? spaceLg,
    double? spaceXl,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? minTapTarget,
    double? iconSizeLg,
  }) {
    return AheadTokens(
      spaceXs: spaceXs ?? this.spaceXs,
      spaceSm: spaceSm ?? this.spaceSm,
      spaceMd: spaceMd ?? this.spaceMd,
      spaceLg: spaceLg ?? this.spaceLg,
      spaceXl: spaceXl ?? this.spaceXl,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      minTapTarget: minTapTarget ?? this.minTapTarget,
      iconSizeLg: iconSizeLg ?? this.iconSizeLg,
    );
  }

  @override
  AheadTokens lerp(covariant ThemeExtension<AheadTokens>? other, double t) {
    if (other is! AheadTokens) {
      return this;
    }
    double l(double a, double b) => lerpDouble(a, b, t) ?? a;
    return AheadTokens(
      spaceXs: l(spaceXs, other.spaceXs),
      spaceSm: l(spaceSm, other.spaceSm),
      spaceMd: l(spaceMd, other.spaceMd),
      spaceLg: l(spaceLg, other.spaceLg),
      spaceXl: l(spaceXl, other.spaceXl),
      radiusSm: l(radiusSm, other.radiusSm),
      radiusMd: l(radiusMd, other.radiusMd),
      radiusLg: l(radiusLg, other.radiusLg),
      minTapTarget: l(minTapTarget, other.minTapTarget),
      iconSizeLg: l(iconSizeLg, other.iconSizeLg),
    );
  }
}

/// Shorthand for reading [AheadTokens] from the current theme.
extension AheadTokensContext on BuildContext {
  AheadTokens get tokens =>
      Theme.of(this).extension<AheadTokens>() ?? const AheadTokens();
}
