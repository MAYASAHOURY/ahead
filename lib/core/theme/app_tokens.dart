import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Brand seed. Kept for the dark theme, which still derives its colours from
/// it; the light theme uses the explicit [AheadPalette] below.
const Color kAheadSeedColor = Color(0xFF2F5DA8);

/// Font family bundled in `assets/fonts/heebo/` (SIL OFL 1.1).
const String kAheadFontFamily = 'Heebo';

/// 'wght' axis value used for FontWeight.w400 text. Heebo Regular is light,
/// so body text renders slightly heavier (450) for legibility.
const double kRegularWeightAxis = 450;

/// Continuous ("squircle") corners, the smooth iOS shape, in place of plain
/// circular ones.
RoundedSuperellipseBorder aheadShape(
  double radius, {
  BorderSide side = BorderSide.none,
}) => RoundedSuperellipseBorder(
  side: side,
  borderRadius: BorderRadius.circular(radius),
);

/// The colour families used to give content a meaning at a glance:
/// lectures, assignments, done, Moodle/courses and AI-generated content.
enum AheadTone {
  /// Plain card on the cream background.
  neutral,

  /// Lectures and the next lecture.
  blush,

  /// Assignments and deadlines.
  butter,

  /// Done, submitted, positive feedback.
  sage,

  /// Moodle, courses and connections.
  powder,

  /// AI-generated or sample summaries.
  lilac,
}

/// ahead's light palette: warm cream surfaces, deep charcoal ink and five
/// pastel families. Every `on…` colour was measured against its background
/// at a contrast of at least 4.5:1 (NFR-8).
@immutable
class AheadPalette extends ThemeExtension<AheadPalette> {
  const AheadPalette({
    this.canvas = const Color(0xFFF6F2EB),
    this.paper = const Color(0xFFFFFDFA),
    this.ink = const Color(0xFF1F1D1A),
    this.inkSoft = const Color(0xFF5E5850),
    this.hairline = const Color(0xFFE7E0D3),
    this.blush = const Color(0xFFF8DCE4),
    this.onBlush = const Color(0xFF8A2C4A),
    this.butter = const Color(0xFFF7EBB4),
    this.onButter = const Color(0xFF6E5300),
    this.sage = const Color(0xFFDCE8D2),
    this.onSage = const Color(0xFF35592A),
    this.powder = const Color(0xFFDAE9F5),
    this.onPowder = const Color(0xFF26527A),
    this.lilac = const Color(0xFFE8DFF8),
    this.onLilac = const Color(0xFF55409A),
  });

  /// Screen background.
  final Color canvas;

  /// Cards and grouped lists.
  final Color paper;

  /// Primary text, icons and the main action.
  final Color ink;

  /// Secondary text.
  final Color inkSoft;

  /// Separators and field borders.
  final Color hairline;

  final Color blush;
  final Color onBlush;
  final Color butter;
  final Color onButter;
  final Color sage;
  final Color onSage;
  final Color powder;
  final Color onPowder;
  final Color lilac;
  final Color onLilac;

  /// Background and foreground of [tone].
  ({Color background, Color foreground}) tone(AheadTone tone) => switch (tone) {
    AheadTone.neutral => (background: paper, foreground: ink),
    AheadTone.blush => (background: blush, foreground: onBlush),
    AheadTone.butter => (background: butter, foreground: onButter),
    AheadTone.sage => (background: sage, foreground: onSage),
    AheadTone.powder => (background: powder, foreground: onPowder),
    AheadTone.lilac => (background: lilac, foreground: onLilac),
  };

  /// The brand accent (berry): links, the selected tab, focus, the bell.
  Color get accent => onBlush;

  /// "Done": filled check marks and switches that are on.
  Color get done => const Color(0xFF4B7F3F);

  /// A surface lit from above: a touch of white fading into [tone]'s colour.
  Gradient surface(AheadTone tone) {
    final base = this.tone(tone).background;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: tone == AheadTone.neutral
          ? [Colors.white, base]
          : [Color.lerp(base, Colors.white, 0.5) ?? base, base],
    );
  }

  /// Three layers: a crisp contact edge, a near shadow and a wide ambient
  /// one. Pastel surfaces cast a shadow of their own colour.
  List<BoxShadow> shadow(AheadTone tone) {
    final cast = tone == AheadTone.neutral
        ? const Color(0xFF6B5A45)
        : this.tone(tone).foreground;
    return [
      BoxShadow(color: cast.withValues(alpha: 0.10), spreadRadius: 0.5),
      BoxShadow(
        color: cast.withValues(alpha: 0.06),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
      BoxShadow(
        color: cast.withValues(alpha: 0.10),
        blurRadius: 32,
        spreadRadius: -6,
        offset: const Offset(0, 16),
      ),
    ];
  }

  @override
  AheadPalette copyWith({Color? canvas, Color? paper, Color? ink}) =>
      AheadPalette(
        canvas: canvas ?? this.canvas,
        paper: paper ?? this.paper,
        ink: ink ?? this.ink,
        inkSoft: inkSoft,
        hairline: hairline,
        blush: blush,
        onBlush: onBlush,
        butter: butter,
        onButter: onButter,
        sage: sage,
        onSage: onSage,
        powder: powder,
        onPowder: onPowder,
        lilac: lilac,
        onLilac: onLilac,
      );

  @override
  AheadPalette lerp(covariant ThemeExtension<AheadPalette>? other, double t) {
    if (other is! AheadPalette) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AheadPalette(
      canvas: c(canvas, other.canvas),
      paper: c(paper, other.paper),
      ink: c(ink, other.ink),
      inkSoft: c(inkSoft, other.inkSoft),
      hairline: c(hairline, other.hairline),
      blush: c(blush, other.blush),
      onBlush: c(onBlush, other.onBlush),
      butter: c(butter, other.butter),
      onButter: c(onButter, other.onButter),
      sage: c(sage, other.sage),
      onSage: c(onSage, other.onSage),
      powder: c(powder, other.powder),
      onPowder: c(onPowder, other.onPowder),
      lilac: c(lilac, other.lilac),
      onLilac: c(onLilac, other.onLilac),
    );
  }
}

/// Design tokens (spacing, radii, sizes) exposed through the theme.
///
/// Spacing follows an 8-point grid (with a 4-point half step). Widgets read
/// them with `context.tokens`, never with literals.
@immutable
class AheadTokens extends ThemeExtension<AheadTokens> {
  const AheadTokens({
    this.spaceXs = 4,
    this.spaceSm = 8,
    this.spaceMd = 16,
    this.spaceLg = 24,
    this.spaceXl = 32,
    this.radiusSm = 12,
    this.radiusMd = 18,
    this.radiusLg = 28,
    this.radiusXl = 36,
    this.minTapTarget = 48,
    this.iconSizeLg = 48,
  });

  final double spaceXs;
  final double spaceSm;
  final double spaceMd;
  final double spaceLg;
  final double spaceXl;

  /// Pills and small tags.
  final double radiusSm;

  /// Fields and icon tiles.
  final double radiusMd;

  /// Cards and grouped lists.
  final double radiusLg;

  /// Hero cards and dialogs.
  final double radiusXl;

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
    double? radiusXl,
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
      radiusXl: radiusXl ?? this.radiusXl,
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
      radiusXl: l(radiusXl, other.radiusXl),
      minTapTarget: l(minTapTarget, other.minTapTarget),
      iconSizeLg: l(iconSizeLg, other.iconSizeLg),
    );
  }
}

/// Shorthand for reading [AheadTokens] and [AheadPalette] from the theme.
extension AheadTokensContext on BuildContext {
  AheadTokens get tokens =>
      Theme.of(this).extension<AheadTokens>() ?? const AheadTokens();

  AheadPalette get palette =>
      Theme.of(this).extension<AheadPalette>() ?? const AheadPalette();
}
