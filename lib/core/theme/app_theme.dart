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
    required this.surfaceRaised,
    required this.fillSecondary,
    required this.fillStrong,
    required this.separatorStrong,
    required this.brandPressed,
    required this.thumb,
    required this.glass,
    required this.cardRing,
    required this.cardShadow,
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
    required this.verifiedChannel,
    required this.verifiedBot,
    required this.verifiedRefetcher,
    required this.glassFill,
    required this.glassSheen,
    required this.glassRim,
    required this.glassSelected,
    required this.glassShadow,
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

  final Color surfaceRaised;

  /// Hovers and inputs at rest; the pressed-row highlight here.
  final Color fillSecondary;

  /// Pressed fills.
  final Color fillStrong;
  final Color separatorStrong;
  final Color brandPressed;

  /// The segmented control's sliding thumb.
  final Color thumb;

  /// Floating chrome over content (iOS bars).
  final Color glass;

  /// `--shadow-card`: a soft shadow in light mode, a 1px ring in dark mode.
  final Color cardRing;
  final List<BoxShadow> cardShadow;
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

  /// Gold badge on verified channels (`--verified-channel`).
  final Color verifiedChannel;

  /// Grey badge on Scout (`--verified-bot`).
  final Color verifiedBot;

  /// Purple badge on verified refetchers (`--verified-refetcher`).
  final Color verifiedRefetcher;

  /// Liquid Glass (`--lg-*`): the floating tab bar and header buttons.
  final Color glassFill;
  final Color glassSheen;
  final Color glassRim;
  final Color glassSelected;
  final List<BoxShadow> glassShadow;

  static const light = RefetchColors(
    brand: Color(0xFF4E1CB3),
    brandText: Color(0xFF4E1CB3),
    brandTint: Color(0xFFF3EEFF),
    logoWordmark: Color(0xFF1D1D1F),
    bg: Color(0xFFF5F5F7),
    surface: Color(0xFFFFFFFF),
    surfaceSecondary: Color(0xFFF5F5F7),
    surfaceRaised: Color(0xFFFFFFFF),
    fillSecondary: Color(0x14767680),
    fillStrong: Color(0x33767680),
    separatorStrong: Color(0x24000000),
    brandPressed: Color(0xFF43169C),
    thumb: Color(0xFFFFFFFF),
    glass: Color(0xB8FFFFFF),
    cardRing: Color(0x00000000),
    cardShadow: [
      BoxShadow(color: Color(0x05000000), offset: Offset(0, 1), blurRadius: 1),
      BoxShadow(color: Color(0x08000000), offset: Offset(0, 2), blurRadius: 8),
    ],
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
    verifiedChannel: Color(0xFFE0A100),
    verifiedBot: Color(0xFF8E8E93),
    verifiedRefetcher: Color(0xFF4E1CB3),
    glassFill: Color(0x80FFFFFF),
    glassSheen: Color(0x8CFFFFFF),
    glassRim: Color(0xE6FFFFFF),
    glassSelected: Color(0x12000000),
    glassShadow: [
      BoxShadow(
        color: Color(0x3D000000),
        offset: Offset(0, 12),
        blurRadius: 32,
        spreadRadius: -10,
      ),
      BoxShadow(color: Color(0x12000000), offset: Offset(0, 2), blurRadius: 8),
    ],
  );

  static const dark = RefetchColors(
    brand: Color(0xFF4E1CB3),
    brandText: Color(0xFF9B7CF6),
    brandTint: Color(0x524E1CB3),
    logoWordmark: Color(0xFFFFFFFF),
    bg: Color(0xFF0E0D13),
    surface: Color(0xFF17161E),
    surfaceSecondary: Color(0xFF1F1E28),
    surfaceRaised: Color(0xFF23222D),
    fillSecondary: Color(0x0BFFFFFF),
    fillStrong: Color(0x1FFFFFFF),
    separatorStrong: Color(0x1CFFFFFF),
    brandPressed: Color(0xFF43169C),
    thumb: Color(0x29FFFFFF),
    glass: Color(0xA817161E),
    cardRing: Color(0x0BFFFFFF),
    cardShadow: [],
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
    verifiedChannel: Color(0xFFF2B92B),
    verifiedBot: Color(0xFF8E8C9C),
    verifiedRefetcher: Color(0xFF7C3AED),
    glassFill: Color(0x662C2A3A),
    glassSheen: Color(0x1AFFFFFF),
    glassRim: Color(0x3DFFFFFF),
    glassSelected: Color(0x1AFFFFFF),
    glassShadow: [
      BoxShadow(
        color: Color(0xB3000000),
        offset: Offset(0, 14),
        blurRadius: 36,
        spreadRadius: -10,
      ),
      BoxShadow(color: Color(0x59000000), offset: Offset(0, 2), blurRadius: 8),
    ],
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
      surfaceRaised: c(surfaceRaised, other.surfaceRaised),
      fillSecondary: c(fillSecondary, other.fillSecondary),
      fillStrong: c(fillStrong, other.fillStrong),
      separatorStrong: c(separatorStrong, other.separatorStrong),
      brandPressed: c(brandPressed, other.brandPressed),
      thumb: c(thumb, other.thumb),
      glass: c(glass, other.glass),
      cardRing: c(cardRing, other.cardRing),
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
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
      verifiedChannel: c(verifiedChannel, other.verifiedChannel),
      verifiedBot: c(verifiedBot, other.verifiedBot),
      verifiedRefetcher: c(verifiedRefetcher, other.verifiedRefetcher),
      glassFill: c(glassFill, other.glassFill),
      glassSheen: c(glassSheen, other.glassSheen),
      glassRim: c(glassRim, other.glassRim),
      glassSelected: c(glassSelected, other.glassSelected),
      glassShadow: t < 0.5 ? glassShadow : other.glassShadow,
    );
  }
}

extension RefetchTheme on BuildContext {
  RefetchColors get colors => Theme.of(this).extension<RefetchColors>()!;
}

/// Spacing steps, following the rhythm of Appwrite's Beep app.
abstract final class AppSpace {
  static const double xxs = 4;
  static const double xs = 6;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 32;
}

/// Light and dark themes in the refetch.io look (every colour, font and
/// radius from the web app's tokens), laid out the native way per platform:
/// Cupertino controls and transitions on Apple platforms, Material 3
/// elsewhere.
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

  /// Apple platforms use the system font (SF Pro), as the site does via
  /// `-apple-system`; everywhere else, bundled Inter (`--font-sans`).
  static String? get _body => _apple ? null : 'Inter';

  static ThemeData get light => _build(Brightness.light, RefetchColors.light);
  static ThemeData get dark => _build(Brightness.dark, RefetchColors.dark);

  /// A card (`rounded-card bg-surface shadow-card`).
  static BoxDecoration cardDecoration(RefetchColors c) => BoxDecoration(
    color: c.surface,
    borderRadius: BorderRadius.circular(cardRadius),
    border: Border.all(color: c.cardRing),
    boxShadow: c.cardShadow,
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
      outline: c.separatorStrong,
      outlineVariant: c.separator,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: _body,
    );
    final text = _textTheme(base.textTheme, c);
    final button = text.labelLarge?.copyWith(fontSize: 16); // callout
    const buttonSize = Size(64, 50);

    return base.copyWith(
      textTheme: text,
      extensions: [c],
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      // Apple platforms highlight a pressed row; Android ripples.
      splashFactory: apple ? NoSplash.splashFactory : InkSparkle.splashFactory,
      highlightColor: apple ? c.fillSecondary : null,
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
          side: BorderSide(color: c.cardRing),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      // One filled (`primary`) action per view, in the logo purple.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.brand,
          foregroundColor: Colors.white,
          overlayColor: c.brandPressed,
          disabledBackgroundColor: c.brand.withValues(alpha: 0.5),
          disabledForegroundColor: Colors.white,
          shape: const StadiumBorder(),
          textStyle: button,
          minimumSize: buttonSize,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
        ),
      ),
      // The `secondary` button: a `fill` pill.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.label,
          backgroundColor: c.fill,
          overlayColor: c.fillStrong,
          side: BorderSide.none,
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
      // The site's inputs: `fill-secondary` at rest, the surface and a
      // brand border once focused.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? c.surface
              : c.fillSecondary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: _fieldBorder(Colors.transparent),
        enabledBorder: _fieldBorder(Colors.transparent),
        focusedBorder: _fieldBorder(c.brand.withValues(alpha: 0.4)),
        errorBorder: _fieldBorder(c.down.withValues(alpha: 0.6)),
        focusedErrorBorder: _fieldBorder(c.down.withValues(alpha: 0.6)),
        hintStyle: text.bodyLarge?.copyWith(
          fontSize: 16,
          color: c.labelTertiary,
        ),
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
          (states) => states.contains(WidgetState.selected) ? c.up : c.fill,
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

  static OutlineInputBorder _fieldBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(controlRadius),
    borderSide: BorderSide(color: color),
  );

  /// The site's type scale (DESIGN.md › Typography): titles in Poppins, the
  /// rest in SF Pro on Apple platforms and Inter elsewhere.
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
    // Built on the platform's own style so a null family keeps SF Pro.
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
      displaySmall: title(34, FontWeight.w700, 1.2, -0.4), // large-title
      headlineMedium: title(28, FontWeight.w700, 1.2, -0.3), // title-1
      headlineSmall: title(22, FontWeight.w700, 1.25, -0.2), // title-2
      titleLarge: title(20, FontWeight.w600, 1.3), // title-3
      titleMedium: body(base.titleMedium, 17, FontWeight.w600, 1.3), // headline
      titleSmall: body(base.titleSmall, 15, FontWeight.w600, 1.3),
      bodyLarge: body(base.bodyLarge, 17, FontWeight.w400, 1.45), // body
      bodyMedium: body(base.bodyMedium, 15, FontWeight.w400, 1.45), // subhead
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
