import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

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
    final minButtonSize = Size(tokens.minTapTarget, 54);
    const pill = StadiumBorder();
    final buttonPadding = EdgeInsetsDirectional.symmetric(
      horizontal: tokens.spaceLg,
      vertical: tokens.spaceSm,
    );
    final buttonText = text.labelLarge?.copyWith(
      fontSize: 16.5,
      letterSpacing: -0.1,
    );
    WidgetStateProperty<BorderSide?> focusRing([BorderSide? idle]) =>
        WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused)
              ? BorderSide(color: p.accent, width: 2)
              : idle,
        );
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
        // Clear over the page glow; solid once content scrolls beneath it.
        backgroundColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.scrolledUnder)
              ? p.canvas
              : p.canvas.withValues(alpha: 0),
        ),
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        elevation: 0,
        scrolledUnderElevation: 5,
        shadowColor: const Color(0xFF6B5A45).withValues(alpha: 0.22),
        centerTitle: true,
        // ThemeData only adds font sizes to textTheme when a widget reads it
        // through Theme.of, so styles used directly here need explicit sizes.
        titleTextStyle: text.titleMedium?.copyWith(
          fontSize: 18,
          height: 1.25,
          letterSpacing: -0.2,
          color: p.ink,
        ),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (context) =>
            const AheadBarIcon(icon: CupertinoIcons.back),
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
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(minButtonSize),
          padding: WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(pill),
          textStyle: WidgetStatePropertyAll(buttonText),
          iconSize: const WidgetStatePropertyAll(20),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? p.ink.withValues(alpha: 0.08)
                : p.ink,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? p.ink.withValues(alpha: 0.42)
                : Colors.white,
          ),
          overlayColor: WidgetStatePropertyAll(
            Colors.white.withValues(alpha: 0.08),
          ),
          shadowColor: WidgetStatePropertyAll(p.ink.withValues(alpha: 0.45)),
          elevation: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? 0
                : s.contains(WidgetState.pressed)
                ? 2
                : s.contains(WidgetState.hovered)
                ? 10
                : 7,
          ),
          side: focusRing(),
          backgroundBuilder: _litBackground,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(minButtonSize),
          padding: WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(pill),
          textStyle: WidgetStatePropertyAll(buttonText),
          iconSize: const WidgetStatePropertyAll(20),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? p.ink.withValues(alpha: 0.42)
                : p.ink,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? Colors.white.withValues(alpha: 0.45)
                : Colors.white,
          ),
          overlayColor: WidgetStatePropertyAll(p.ink.withValues(alpha: 0.05)),
          shadowColor: WidgetStatePropertyAll(
            const Color(0xFF6B5A45).withValues(alpha: 0.35),
          ),
          elevation: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? 0
                : s.contains(WidgetState.pressed)
                ? 1
                : 4,
          ),
          side: focusRing(BorderSide(color: p.hairline)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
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
          vertical: 20,
        ),
        hoverColor: Colors.transparent,
        labelStyle: text.bodyLarge?.copyWith(fontSize: 16, color: p.inkSoft),
        floatingLabelStyle: text.bodyLarge?.copyWith(
          fontSize: 16,
          color: p.accent,
          fontWeight: FontWeight.w600,
        ),
        helperStyle: text.bodySmall?.copyWith(fontSize: 12, color: p.inkSoft),
        border: field(p.hairline),
        enabledBorder: field(p.hairline),
        disabledBorder: field(p.hairline.withValues(alpha: 0.6)),
        focusedBorder: field(p.accent, 1.8),
        errorBorder: field(scheme.error),
        focusedErrorBorder: field(scheme.error, 1.6),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 60,
        minVerticalPadding: 12,
        iconColor: p.ink,
        textColor: p.ink,
        titleTextStyle: text.bodyLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          fontVariations: const [FontVariation.weight(600)],
        ),
        subtitleTextStyle: text.bodyMedium?.copyWith(
          fontSize: 14,
          height: 1.4,
          color: p.inkSoft,
        ),
        contentPadding: EdgeInsetsDirectional.symmetric(
          horizontal: tokens.spaceMd,
        ),
        horizontalTitleGap: 14,
      ),
      // Transparent: the shell draws the floating glass capsule and the
      // sliding highlight behind it (lib/app/shell_scaffold.dart).
      navigationBarTheme: NavigationBarThemeData(
        height: 66,
        elevation: 0,
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        // No ripple or press tint, but keyboard and switch-access focus
        // (and a mouse hover on larger screens) must stay visible.
        overlayColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.focused)) {
            return p.accent.withValues(alpha: 0.18);
          }
          if (s.contains(WidgetState.hovered)) {
            return p.accent.withValues(alpha: 0.06);
          }
          return Colors.transparent;
        }),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelPadding: EdgeInsets.zero,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 23,
            color: s.contains(WidgetState.selected) ? p.accent : p.inkSoft,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelSmall?.copyWith(
            fontSize: 11.5,
            height: 1.1,
            letterSpacing: 0,
            color: s.contains(WidgetState.selected) ? p.accent : p.inkSoft,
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
              ? p.done
              : const Color(0xFFD9D1C3);
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        // An invisible icon keeps the thumb full size in both positions, the
        // way an iOS switch looks.
        thumbIcon: const WidgetStatePropertyAll(
          Icon(Icons.circle, color: Colors.transparent),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const CircleBorder(),
        side: BorderSide(color: p.inkSoft.withValues(alpha: 0.75), width: 1.4),
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? (s.contains(WidgetState.disabled)
                    ? p.done.withValues(alpha: 0.5)
                    : p.done)
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(Colors.white),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: aheadShape(tokens.radiusXl),
        titleTextStyle: text.titleLarge?.copyWith(fontSize: 21, color: p.ink),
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
        elevation: 8,
        insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        shape: aheadShape(22),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.accent,
        linearTrackColor: p.hairline,
        circularTrackColor: p.hairline,
        linearMinHeight: 4,
        borderRadius: BorderRadius.circular(2),
        strokeCap: StrokeCap.round,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: p.accent,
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

  /// The light on a filled button: brighter along the top edge, slightly
  /// deeper at the bottom. Works over any button colour; flat when disabled.
  static Widget _litBackground(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    final content = child ?? const SizedBox.shrink();
    if (states.contains(WidgetState.disabled)) return content;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.24),
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0, 0.12, 1],
        ),
      ),
      child: content,
    );
  }

  /// iOS-like hierarchy on Heebo. Weight is reserved for titles: large ones
  /// are bold and tight, row titles medium, everything else regular, so one
  /// thing leads on each card.
  static TextTheme _type(TextTheme t, AheadPalette p) {
    TextStyle? s(TextStyle? style, FontWeight w, [double tracking = 0]) =>
        style?.copyWith(
          fontWeight: w,
          letterSpacing: tracking,
          color: p.ink,
          height: style.height,
        );
    return t.copyWith(
      displaySmall: s(t.displaySmall, FontWeight.w700, -0.9),
      headlineLarge: s(t.headlineLarge, FontWeight.w700, -0.8),
      headlineMedium: s(t.headlineMedium, FontWeight.w700, -0.7),
      headlineSmall: s(t.headlineSmall, FontWeight.w700, -0.5),
      titleLarge: s(t.titleLarge, FontWeight.w700, -0.4),
      titleMedium: s(t.titleMedium, FontWeight.w600, -0.1),
      titleSmall: s(t.titleSmall, FontWeight.w600),
      bodyLarge: s(t.bodyLarge, FontWeight.w400),
      bodyMedium: s(t.bodyMedium, FontWeight.w400),
      bodySmall: t.bodySmall?.copyWith(color: p.inkSoft, letterSpacing: 0),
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

/// A round, raised icon for the top bar (back, home, notifications).
class AheadBarIcon extends StatelessWidget {
  const AheadBarIcon({required this.icon, super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final light = Theme.of(context).brightness == Brightness.light;
    if (!light) return Icon(icon);
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        shape: const CircleBorder(),
        color: Colors.white.withValues(alpha: 0.88),
        shadows: palette.shadow(AheadTone.neutral),
      ),
      child: Icon(icon, size: 20, color: palette.ink),
    );
  }
}
