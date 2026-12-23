import 'package:material_ui/material_ui.dart';

/// Color scheme configuration for [Lurp] widgets.
///
/// Uses standard `dart:ui` [Color] and [Brightness] types so it works cleanly
/// in both `package:flutter/material.dart` and `package:material_ui/material_ui.dart` apps.
///
/// Use one of the built-in presets ([LurpTheme.dark], [LurpTheme.light])
/// or customize via [copyWith] / the constructor.
class LurpTheme {
  const LurpTheme({
    this.brightness = Brightness.dark,
    this.background = const Color(0xFF0D0D0D),
    this.primary = _defaultPrimary,
    this.onPrimary = _defaultOnPrimary,
    this.secondary = _defaultSecondary,
    this.onSecondary = _defaultOnSecondary,
    this.surface = const Color(0xFF1A1A1A),
    this.onSurface = const Color(0xFFA0A0A0),
    this.onSurfaceVariant = const Color(0xFFCACACA),
    this.error = const Color(0xFFFF270A),
  });

  /// Returns [LurpTheme.dark] or [LurpTheme.light] for the given [brightness].
  factory LurpTheme.fromBrightness(Brightness brightness) {
    return brightness == Brightness.dark ? LurpTheme.dark : LurpTheme.light;
  }

  static const Color _defaultPrimary = Color(0xFFF46D00);
  static const Color _defaultSecondary = Color(0xFF192333);
  static const Color _defaultOnPrimary = Color(0xFFFFFFFF);
  static const Color _defaultOnSecondary = Color(0xFFFAFAFA);

  /// Default dark Lurp color scheme.
  static const LurpTheme dark = LurpTheme(
    brightness: Brightness.dark,
    background: Color(0xFF0D0D0D),
    primary: _defaultPrimary,
    onPrimary: _defaultOnPrimary,
    secondary: _defaultSecondary,
    onSecondary: _defaultOnSecondary,
    surface: Color(0xFF1A1A1A),
    onSurface: Color(0xFFA0A0A0),
    onSurfaceVariant: Color(0xFFCACACA),
    error: Color(0xFFFF270A),
  );

  /// Default light Lurp color scheme.
  static const LurpTheme light = LurpTheme(
    brightness: Brightness.light,
    background: Color(0xFFF5F5F5),
    primary: _defaultPrimary,
    onPrimary: _defaultOnPrimary,
    secondary: Color(0xFFCED8E7),
    onSecondary: Color(0xFF000000),
    surface: Color(0xFFE2E2E2),
    onSurface: Color(0xFF363636),
    onSurfaceVariant: Color(0xFF222222),
    error: Color(0xFFFF270A),
  );

  final Brightness brightness;
  final Color background;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color surface;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color error;

  LurpTheme copyWith({
    Brightness? brightness,
    Color? background,
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? surface,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? error,
  }) {
    return LurpTheme(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      error: error ?? this.error,
    );
  }

  ColorScheme toColorScheme() {
    return ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: onSecondary,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      error: error,
      onError: const Color(0xFFFFFFFF),
    );
  }

  ThemeData toThemeData(ThemeData base) {
    final colors = toColorScheme();

    return base.copyWith(
      colorScheme: colors,
      brightness: colors.brightness,
      primaryColor: colors.primary,
      scaffoldBackgroundColor: background,
      cardColor: colors.surface,
      dividerColor: colors.onSurface,
      iconTheme: base.iconTheme.copyWith(color: colors.onSurface),
      textTheme: base.textTheme.apply(
        bodyColor: colors.onSurface,
        displayColor: colors.onSurface,
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.5),
          ),
          elevation: 0,
          backgroundColor: colors.secondary,
          foregroundColor: colors.onSecondary,
          shadowColor: Colors.transparent,
          surfaceTintColor: background,
          iconColor: colors.onSurface,
          overlayColor: colors.onSurface,
        ),
      ),
    );
  }
}
