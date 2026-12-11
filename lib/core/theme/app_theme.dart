import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// The single source of ahead's Material 3 theme.
abstract final class AheadTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    const tokens = AheadTokens();
    final scheme = ColorScheme.fromSeed(
      seedColor: kAheadSeedColor,
      brightness: brightness,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: kAheadFontFamily,
    );
    final minButtonSize = Size(tokens.minTapTarget, tokens.minTapTarget);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.radiusMd),
    );
    final buttonPadding = EdgeInsetsDirectional.symmetric(
      horizontal: tokens.spaceLg,
      vertical: tokens.spaceSm,
    );

    return base.copyWith(
      textTheme: _withWeightAxis(base.textTheme),
      primaryTextTheme: _withWeightAxis(base.primaryTextTheme),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: const [tokens],
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusLg),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minButtonSize,
          padding: buttonPadding,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minButtonSize,
          padding: buttonPadding,
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: minButtonSize),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minButtonSize),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: tokens.minTapTarget,
        contentPadding: EdgeInsetsDirectional.symmetric(
          horizontal: tokens.spaceMd,
        ),
      ),
    );
  }

  /// Heebo is bundled as a variable font, so each style's [FontWeight] is
  /// mirrored onto the 'wght' axis to render the intended weight.
  ///
  /// Heebo's Regular (400) has thin strokes at body sizes; "regular" text is
  /// rendered at [kRegularWeightAxis] for legibility on small screens (NFR-8).
  static TextTheme _withWeightAxis(TextTheme theme) {
    TextStyle? apply(TextStyle? style) {
      if (style == null) {
        return null;
      }
      final weight = (style.fontWeight ?? FontWeight.w400).value;
      final axis = weight == 400 ? kRegularWeightAxis : weight.toDouble();
      return style.copyWith(fontVariations: [FontVariation.weight(axis)]);
    }

    return theme.copyWith(
      displayLarge: apply(theme.displayLarge),
      displayMedium: apply(theme.displayMedium),
      displaySmall: apply(theme.displaySmall),
      headlineLarge: apply(theme.headlineLarge),
      headlineMedium: apply(theme.headlineMedium),
      headlineSmall: apply(theme.headlineSmall),
      titleLarge: apply(theme.titleLarge),
      titleMedium: apply(theme.titleMedium),
      titleSmall: apply(theme.titleSmall),
      bodyLarge: apply(theme.bodyLarge),
      bodyMedium: apply(theme.bodyMedium),
      bodySmall: apply(theme.bodySmall),
      labelLarge: apply(theme.labelLarge),
      labelMedium: apply(theme.labelMedium),
      labelSmall: apply(theme.labelSmall),
    );
  }
}
