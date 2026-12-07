import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Refetch's colour tokens, copied from refetch.io (`src/styles/app.css`,
/// documented in the web repo's DESIGN.md). Where each value came from is
/// recorded in docs/BRANDING.md.
@immutable
class RefetchColors extends ThemeExtension<RefetchColors> {
  const RefetchColors({
    required this.brand,
    required this.brandText,
    required this.brandTint,
    required this.logoWordmark,
    required this.bg,
    required this.surface,
    required this.surfaceSecondary,
    required this.cardEdge,
    required this.borderStrong,
    required this.pressed,
    required this.label,
    required this.labelSecondary,
    required this.labelTertiary,
    required this.labelQuaternary,
    required this.separator,
    required this.fill,
    required this.up,
    required this.upTint,
    required this.down,
    required this.downTint,
  });

  /// The logo mark, primary buttons, selection. Same in both themes.
  final Color brand;

  /// Links and accents on surfaces; lifted in dark mode for contrast.
  final Color brandText;
  final Color brandTint;
  final Color logoWordmark;
  final Color bg;
  final Color surface;
  final Color surfaceSecondary;

  /// A card's hairline outline: light mode outlines cards, dark mode lifts
  /// them with their fill alone.
  final Color cardEdge;

  /// The outline of fields and secondary buttons.
  final Color borderStrong;

  /// The highlight under a pressed row.
  final Color pressed;
  final Color label;
  final Color labelSecondary;
  final Color labelTertiary;
  final Color labelQuaternary;
  final Color separator;
  final Color fill;
  final Color up;
  final Color upTint;
  final Color down;
  final Color downTint;

  static const light = RefetchColors(
    brand: Color(0xFF4E1CB3),
    brandText: Color(0xFF4E1CB3),
    brandTint: Color(0xFFF3EEFF),
    logoWordmark: Color(0xFF1D1D1F),
    bg: Color(0xFFF5F5F7),
    surface: Color(0xFFFFFFFF),
    surfaceSecondary: Color(0xFFF5F5F7),
    cardEdge: Color(0x0F000000),
    borderStrong: Color(0x29000000),
    pressed: Color(0x0A000000),
    label: Color(0xFF1D1D1F),
    labelSecondary: Color(0xFF6E6E73),
    labelTertiary: Color(0xFF86868B),
    labelQuaternary: Color(0xFFAEAEB2),
    separator: Color(0x14000000),
    fill: Color(0x1F767680),
    up: Color(0xFF16A34A),
    upTint: Color(0xFFE9F8EF),
    down: Color(0xFFDC2626),
    downTint: Color(0xFFFDEDED),
  );

  static const dark = RefetchColors(
    brand: Color(0xFF4E1CB3),
    brandText: Color(0xFF9B7CF6),
    brandTint: Color(0x524E1CB3),
    logoWordmark: Color(0xFFFFFFFF),
    bg: Color(0xFF0E0D13),
    surface: Color(0xFF17161E),
    surfaceSecondary: Color(0xFF1F1E28),
    cardEdge: Color(0x00000000),
    borderStrong: Color(0x24FFFFFF),
    pressed: Color(0x14FFFFFF),
    label: Color(0xFFF3F2F7),
    labelSecondary: Color(0xFFA9A7B5),
    labelTertiary: Color(0xFF7A788A),
    labelQuaternary: Color(0xFF4F4D5E),
    separator: Color(0x12FFFFFF),
    fill: Color(0x12FFFFFF),
    up: Color(0xFF30D158),
    upTint: Color(0x2430D158),
    down: Color(0xFFFF453A),
    downTint: Color(0x24FF453A),
  );

  @override
  RefetchColors copyWith() => this;

  @override
  RefetchColors lerp(RefetchColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return RefetchColors(
      brand: c(brand, other.brand),
      brandText: c(brandText, other.brandText),
      brandTint: c(brandTint, other.brandTint),
      logoWordmark: c(logoWordmark, other.logoWordmark),
      bg: c(bg, other.bg),
      surface: c(surface, other.surface),
      surfaceSecondary: c(surfaceSecondary, other.surfaceSecondary),
      cardEdge: c(cardEdge, other.cardEdge),
      borderStrong: c(borderStrong, other.borderStrong),
      pressed: c(pressed, other.pressed),
      label: c(label, other.label),
      labelSecondary: c(labelSecondary, other.labelSecondary),
      labelTertiary: c(labelTertiary, other.labelTertiary),
      labelQuaternary: c(labelQuaternary, other.labelQuaternary),
      separator: c(separator, other.separator),
      fill: c(fill, other.fill),
      up: c(up, other.up),
      upTint: c(upTint, other.upTint),
      down: c(down, other.down),
      downTint: c(downTint, other.downTint),
    );
  }
}

extension RefetchTheme on BuildContext {
  RefetchColors get colors => Theme.of(this).extension<RefetchColors>()!;
}

/// Spacing steps, shared with Appwrite's Beep.
abstract final class AppSpace {
  static const double xxs = 4;
  static const double xs = 6;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 32;
}

/// Light and dark themes in the refetch.io look, made native per platform:
/// Cupertino controls, transitions and system font on Apple platforms,
/// Material 3 with Roboto on Android. Poppins stays the brand face for
/// titles; the Refetch purple is the one accent.
class AppTheme {
  AppTheme._();

  /// Card radius (`rounded-card`) and control radius (`rounded-control`).
  static const double cardRadius = 20;
  static const double controlRadius = 12;

  /// Text and single-column lists stop growing here on tablets.
  static const double readingWidth = 680;

  static const display = 'Poppins';

  static bool get _apple => switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => true,
    _ => false,
  };

  /// The system font on iOS (SF Pro) and Android (Roboto); bundled Inter on
  /// desktops, whose system faces read poorly at these sizes.
  static String? get _body => switch (defaultTargetPlatform) {
    TargetPlatform.iOS ||
    TargetPlatform.macOS ||
    TargetPlatform.android ||
    TargetPlatform.fuchsia => null,
    _ => 'Inter',
  };

  static ThemeData get light => _build(Brightness.light, RefetchColors.light);
  static ThemeData get dark => _build(Brightness.dark, RefetchColors.dark);

  /// A card: the surface fill, plus a hairline edge in light mode.
  static BoxDecoration cardDecoration(RefetchColors c) => BoxDecoration(
    color: c.surface,
    borderRadius: BorderRadius.circular(cardRadius),
    border: Border.all(color: c.cardEdge, width: 0.5),
  );

  static ThemeData _build(Brightness brightness, RefetchColors c) {
    final apple = _apple;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.brandText,
      onPrimary: brightness == Brightness.light
          ? Colors.white
          : const Color(0xFF0E0D13),
      primaryContainer: c.brandTint,
      onPrimaryContainer: c.brandText,
      secondary: c.labelSecondary,
      onSecondary: c.surface,
      error: c.down,
      onError: Colors.white,
      surface: c.surface,
      onSurface: c.label,
      onSurfaceVariant: c.labelSecondary,
      surfaceContainerLowest: c.bg,
      surfaceContainerLow: c.bg,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surface,
      surfaceContainerHighest: c.surfaceSecondary,
      outline: c.borderStrong,
      outlineVariant: c.separator,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: _body,
    );
    final text = _textTheme(base.textTheme, c);
    final button = text.titleMedium;
    const buttonSize = Size(64, 50);
    final edge = BorderSide(color: c.cardEdge, width: 0.5);

    return base.copyWith(
      textTheme: text,
      extensions: [c],
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      // Apple platforms highlight a pressed row; Android ripples.
      splashFactory: apple ? NoSplash.splashFactory : InkSparkle.splashFactory,
      highlightColor: apple ? c.pressed : null,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: c.brandText,
        scaffoldBackgroundColor: c.bg,
        barBackgroundColor: c.bg,
        textTheme: CupertinoTextThemeData(
          primaryColor: c.brandText,
          navLargeTitleTextStyle: text.displaySmall,
          navTitleTextStyle: const CupertinoTextThemeData().navTitleTextStyle
              .copyWith(color: c.label),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: c.separator,
        thickness: 0.5,
        space: 0.5,
      ),
      // Header controls take the accent on Apple platforms, as UIKit tints
      // bar buttons; Material keeps them in the foreground colour.
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: apple ? c.brandText : c.label,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.label,
        iconTheme: IconThemeData(color: apple ? c.brandText : c.label),
        actionsIconTheme: IconThemeData(color: apple ? c.brandText : c.label),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: apple ? text.titleMedium : text.headlineSmall,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.brandText,
        unselectedLabelColor: c.labelSecondary,
        labelStyle: text.titleSmall,
        unselectedLabelStyle: text.titleSmall,
        indicatorColor: c.brandText,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: c.separator,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: edge,
        ),
        clipBehavior: Clip.antiAlias,
      ),
      // One filled action per view, in the logo purple with white text.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.brand,
          foregroundColor: Colors.white,
          disabledBackgroundColor: c.brand.withValues(alpha: 0.5),
          disabledForegroundColor: Colors.white,
          shape: const StadiumBorder(),
          textStyle: button,
          minimumSize: buttonSize,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
        ),
      ),
      // The secondary action: a card-coloured pill with a hairline edge.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.label,
          backgroundColor: c.surface,
          side: BorderSide(color: c.borderStrong, width: 0.5),
          shape: const StadiumBorder(),
          textStyle: button,
          minimumSize: buttonSize,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.brandText,
          textStyle: text.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.brand,
        foregroundColor: Colors.white,
        elevation: 2,
        extendedTextStyle: text.labelLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpace.m,
          vertical: 14,
        ),
        border: _fieldBorder(c.borderStrong, 0.5),
        enabledBorder: _fieldBorder(c.borderStrong, 0.5),
        focusedBorder: _fieldBorder(c.brandText, 1.5),
        errorBorder: _fieldBorder(c.down, 1),
        focusedErrorBorder: _fieldBorder(c.down, 1.5),
        hintStyle: text.bodyLarge?.copyWith(color: c.labelTertiary),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.brandText,
        selectionHandleColor: c.brandText,
        selectionColor: c.brandText.withValues(alpha: 0.25),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(controlRadius),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? c.brand : c.fill,
        ),
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.bg,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: c.labelQuaternary,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.labelSecondary),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.labelSecondary,
        titleTextStyle: text.bodyLarge,
        subtitleTextStyle: text.bodySmall?.copyWith(color: c.labelSecondary),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.brandText),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(controlRadius),
        borderSide: BorderSide(color: color, width: width),
      );

  /// The site's type scale (DESIGN.md › Typography) on the iOS sizes: titles
  /// in Poppins, the rest in the platform's own font.
  static TextTheme _textTheme(TextTheme base, RefetchColors c) {
    TextStyle title(
      double size,
      FontWeight weight,
      double height, [
      double tracking = 0,
    ]) => TextStyle(
      fontFamily: display,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: tracking,
      color: c.label,
    );
    // Built on the platform's own style so a null family keeps SF / Roboto.
    TextStyle body(
      TextStyle? from,
      double size,
      FontWeight weight,
      double height, [
      Color? color,
    ]) => (from ?? const TextStyle()).copyWith(
      fontFamily: _body,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: 0,
      color: color ?? c.label,
    );

    return base.copyWith(
      displaySmall: title(34, FontWeight.w600, 1.2, -0.4), // large-title
      headlineMedium: title(28, FontWeight.w600, 1.2, -0.3), // title-1
      headlineSmall: title(22, FontWeight.w600, 1.25, -0.2), // title-2
      titleLarge: title(20, FontWeight.w600, 1.3, -0.2), // title-3
      titleMedium: body(base.titleMedium, 17, FontWeight.w600, 1.3),
      titleSmall: body(base.titleSmall, 15, FontWeight.w600, 1.3),
      bodyLarge: body(base.bodyLarge, 17, FontWeight.w400, 1.45),
      bodyMedium: body(base.bodyMedium, 15, FontWeight.w400, 1.45),
      bodySmall: body(
        base.bodySmall,
        13,
        FontWeight.w400,
        1.35,
        c.labelSecondary,
      ),
      labelLarge: body(base.labelLarge, 15, FontWeight.w600, 1.2),
      labelMedium: body(base.labelMedium, 13, FontWeight.w600, 1.2),
      labelSmall: body(
        base.labelSmall,
        12,
        FontWeight.w500,
        1.2,
        c.labelTertiary,
      ),
    );
  }
}
