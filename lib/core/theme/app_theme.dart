import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// The single source of ahead's theme.
///
/// Light mode is ahead's own visual system: warm cream canvas, charcoal ink,
/// pastel accents, pill buttons and soft cards. Material widgets are kept
/// (behaviour, semantics and tests depend on them) and restyled here, so
/// screens never restyle them locally.
abstract final class AheadTheme {
  static ThemeData light() => _light();

  /// Dark mode still uses the seed-derived Material scheme (not redesigned).
  static ThemeData dark() => _seeded(Brightness.dark);

  static ThemeData _light() {
    const tokens = AheadTokens();
    const p = AheadPalette();
    final scheme =
        ColorScheme.fromSeed(
          seedColor: kAheadSeedColor,
          brightness: Brightness.light,
        ).copyWith(
          primary: p.ink,
          onPrimary: Colors.white,
          primaryContainer: p.butter,
          onPrimaryContainer: p.onButter,
          secondary: p.inkSoft,
          onSecondary: Colors.white,
          secondaryContainer: p.powder,
          onSecondaryContainer: p.onPowder,
          tertiary: p.onLilac,
          onTertiary: Colors.white,
          tertiaryContainer: p.lilac,
          onTertiaryContainer: p.onLilac,
          error: const Color(0xFFB3261E),
          onError: Colors.white,
          errorContainer: const Color(0xFFFBE3E0),
          onErrorContainer: const Color(0xFF7A1F17),
          surface: p.canvas,
          onSurface: p.ink,
          onSurfaceVariant: p.inkSoft,
          surfaceTint: Colors.transparent,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: p.paper,
          surfaceContainer: const Color(0xFFF1EBE1),
          surfaceContainerHigh: const Color(0xFFECE5D9),
          surfaceContainerHighest: const Color(0xFFE6DED0),
          outline: const Color(0xFFBDB3A3),
          outlineVariant: p.hairline,
          inverseSurface: p.ink,
          onInverseSurface: p.canvas,
          inversePrimary: p.butter,
          shadow: p.ink,
        );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: kAheadFontFamily,
      scaffoldBackgroundColor: p.canvas,
      splashFactory: InkSparkle.constantTurbulenceSeedSplashFactory,
    );
    final text = _withWeightAxis(_type(base.textTheme, p));
    final minButtonSize = Size(tokens.minTapTarget, 52);
    const pill = StadiumBorder();
    final buttonPadding = EdgeInsetsDirectional.symmetric(
      horizontal: tokens.spaceLg,
      vertical: tokens.spaceSm,
    );
    final buttonText = text.labelLarge?.copyWith(fontSize: 16);
    OutlineInputBorder field(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: _withWeightAxis(base.primaryTextTheme),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: const [tokens, p],
      dividerTheme: DividerThemeData(color: p.hairline, thickness: 1, space: 1),
      appBarTheme: AppBarThemeData(
        backgroundColor: p.canvas,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: tokens.spaceMd,
        // ThemeData only adds font sizes to textTheme when a widget reads it
        // through Theme.of, so styles used directly here need explicit sizes.
        titleTextStyle: text.headlineSmall?.copyWith(
          fontSize: 28,
          height: 1.2,
          fontWeight: FontWeight.w800,
          fontVariations: const [FontVariation.weight(800)],
          letterSpacing: -0.4,
          color: p.ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.paper,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusLg),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: p.ink.withValues(alpha: 0.10),
          disabledForegroundColor: p.ink.withValues(alpha: 0.42),
          minimumSize: minButtonSize,
          padding: buttonPadding,
          shape: pill,
          textStyle: buttonText,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(minButtonSize),
          padding: WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(pill),
          textStyle: WidgetStatePropertyAll(buttonText),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? p.ink.withValues(alpha: 0.42)
                : p.ink,
          ),
          backgroundColor: WidgetStatePropertyAll(p.paper),
          side: WidgetStateProperty.resolveWith(
            (s) => BorderSide(
              color: s.contains(WidgetState.disabled)
                  ? p.hairline
                  : p.ink.withValues(alpha: 0.85),
              width: 1.2,
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: Size(tokens.minTapTarget, tokens.minTapTarget),
          shape: pill,
          textStyle: text.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            fontVariations: const [FontVariation.weight(700)],
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: Size(tokens.minTapTarget, tokens.minTapTarget),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsetsDirectional.symmetric(
          horizontal: tokens.spaceMd,
          vertical: 18,
        ),
        hoverColor: Colors.transparent,
        labelStyle: text.bodyLarge?.copyWith(fontSize: 16, color: p.inkSoft),
        floatingLabelStyle: text.bodyLarge?.copyWith(
          fontSize: 16,
          color: p.ink,
          fontWeight: FontWeight.w600,
        ),
        helperStyle: text.bodySmall?.copyWith(fontSize: 12, color: p.inkSoft),
        border: field(p.hairline),
        enabledBorder: field(p.hairline),
        disabledBorder: field(p.hairline.withValues(alpha: 0.6)),
        focusedBorder: field(p.ink, 1.6),
        errorBorder: field(scheme.error),
        focusedErrorBorder: field(scheme.error, 1.6),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 56,
        iconColor: p.ink,
        textColor: p.ink,
        titleTextStyle: text.bodyLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          fontVariations: const [FontVariation.weight(600)],
        ),
        subtitleTextStyle: text.bodyMedium?.copyWith(
          fontSize: 14,
          color: p.inkSoft,
        ),
        contentPadding: EdgeInsetsDirectional.symmetric(
          horizontal: tokens.spaceMd,
        ),
        horizontalTitleGap: 14,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: p.paper.withValues(alpha: 0.96),
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.ink,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 22,
            color: s.contains(WidgetState.selected) ? Colors.white : p.inkSoft,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelSmall?.copyWith(
            fontSize: 12,
            color: s.contains(WidgetState.selected) ? p.ink : p.inkSoft,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w600,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) {
            return p.hairline;
          }
          return s.contains(WidgetState.selected)
              ? p.onSage
              : const Color(0xFFDCD4C6);
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        thumbIcon: const WidgetStatePropertyAll(null),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(color: p.inkSoft, width: 1.6),
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? (s.contains(WidgetState.disabled)
                    ? p.ink.withValues(alpha: 0.38)
                    : p.ink)
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(Colors.white),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusXl),
        ),
        titleTextStyle: text.titleLarge?.copyWith(fontSize: 22, color: p.ink),
        contentTextStyle: text.bodyLarge?.copyWith(
          fontSize: 16,
          color: p.inkSoft,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.ink,
        contentTextStyle: text.bodyMedium?.copyWith(
          fontSize: 15,
          color: Colors.white,
        ),
        actionTextColor: p.butter,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.ink,
        linearTrackColor: p.hairline,
        circularTrackColor: p.hairline,
        linearMinHeight: 4,
        borderRadius: BorderRadius.circular(2),
        strokeCap: StrokeCap.round,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: p.onBlush,
        textColor: Colors.white,
      ),
      expansionTileTheme: ExpansionTileThemeData(
        iconColor: p.ink,
        collapsedIconColor: p.inkSoft,
        textColor: p.ink,
        collapsedTextColor: p.ink,
        shape: const Border(),
        collapsedShape: const Border(),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.ink,
          borderRadius: BorderRadius.circular(tokens.radiusSm),
        ),
        textStyle: text.bodySmall?.copyWith(fontSize: 13, color: Colors.white),
      ),
    );
  }

  /// The Sprint 01 Material theme, derived from [kAheadSeedColor].
  static ThemeData _seeded(Brightness brightness) {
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
      borderRadius: BorderRadius.circular(12),
    );
    final buttonPadding = EdgeInsetsDirectional.symmetric(
      horizontal: tokens.spaceLg,
      vertical: tokens.spaceSm,
    );
    return base.copyWith(
      textTheme: _withWeightAxis(base.textTheme),
      primaryTextTheme: _withWeightAxis(base.primaryTextTheme),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: const [tokens, AheadPalette()],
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
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  /// iOS-like hierarchy on Heebo: heavy, slightly tightened headings and
  /// comfortable body text. Sizes stay close to Material's so layouts and
  /// 200% text scaling behave as before.
  static TextTheme _type(TextTheme t, AheadPalette p) {
    TextStyle? s(TextStyle? style, FontWeight w, [double tracking = 0]) =>
        style?.copyWith(
          fontWeight: w,
          letterSpacing: tracking,
          color: p.ink,
          height: style.height,
        );
    return t.copyWith(
      displaySmall: s(t.displaySmall, FontWeight.w800, -0.8),
      headlineLarge: s(t.headlineLarge, FontWeight.w800, -0.6),
      headlineMedium: s(t.headlineMedium, FontWeight.w800, -0.5),
      headlineSmall: s(t.headlineSmall, FontWeight.w700, -0.3),
      titleLarge: s(t.titleLarge, FontWeight.w700, -0.2),
      titleMedium: s(t.titleMedium, FontWeight.w600),
      titleSmall: s(t.titleSmall, FontWeight.w600),
      bodyLarge: s(t.bodyLarge, FontWeight.w400),
      bodyMedium: s(t.bodyMedium, FontWeight.w400),
      bodySmall: t.bodySmall?.copyWith(color: p.inkSoft),
      labelLarge: s(t.labelLarge, FontWeight.w600),
      labelMedium: s(t.labelMedium, FontWeight.w600),
      labelSmall: s(t.labelSmall, FontWeight.w600),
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
