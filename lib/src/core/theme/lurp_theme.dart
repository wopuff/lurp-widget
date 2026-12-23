// ignore_for_file: deprecated_member_use

import 'package:material_ui/material_ui.dart';
import 'package:lurp/src/core/theme/build_theme.dart';
import 'package:lurp/src/core/theme/theme_values.dart';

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
    this.primary = ThemeValues.primary,
    this.onPrimary = ThemeValues.onPrimary,
    this.secondary = ThemeValues.secondary,
    this.onSecondary = ThemeValues.onSecondary,
    this.surface = const Color(0xFF1A1A1A),
    this.onSurface = const Color(0xFFA0A0A0),
    this.onSurfaceVariant = const Color(0xFFCACACA),
    this.error = const Color(0xFFFF270A),
  });

  /// Returns [LurpTheme.dark] or [LurpTheme.light] for the given [brightness].
  factory LurpTheme.fromBrightness(Brightness brightness) {
    return brightness == Brightness.dark ? LurpTheme.dark : LurpTheme.light;
  }

  /// Default dark Lurp color scheme.
  static const LurpTheme dark = LurpTheme(
    brightness: Brightness.dark,
    background: Color(0xFF0D0D0D),
    primary: ThemeValues.primary,
    onPrimary: ThemeValues.onPrimary,
    secondary: ThemeValues.secondary,
    onSecondary: ThemeValues.onSecondary,
    surface: Color(0xFF1A1A1A),
    onSurface: Color(0xFFA0A0A0),
    onSurfaceVariant: Color(0xFFCACACA),
    error: Color(0xFFFF270A),
  );

  /// Default light Lurp color scheme.
  static const LurpTheme light = LurpTheme(
    brightness: Brightness.light,
    background: Color(0xFFF5F5F5),
    primary: ThemeValues.primary,
    onPrimary: ThemeValues.onPrimary,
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
      background: background,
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

  ThemeData toThemeData() => buildTheme(toColorScheme());
}
