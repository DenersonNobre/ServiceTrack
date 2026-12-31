// Tema global do ServiceTrack isolado sobre flex_color_scheme (Styleguide v2.1).
//
// SRP: centralizar ThemeData Light/Dark consumindo exclusivamente AppColors.
// Nenhuma outra camada importa flex_color_scheme diretamente.

import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import '../../core/ui/service_track_colors.dart';

/// Temas canônicos Light e Dark do ServiceTrack.
abstract final class IAppTheme {
  /// Família tipográfica para títulos e destaque de impacto.
  static const fontOswald = 'Oswald';

  /// Família tipográfica principal para corpo, rótulos e interface compacta.
  static const fontBody = 'RobotoCondensed';

  /// Família tipográfica legado mantida para compatibilidade com relatórios.
  static const fontSans = 'PlusJakartaSans';

  /// Família monoespaçada para códigos de OS, GPS e timestamps.
  static const fontMono = 'JetBrainsMono';

  static const FlexSchemeColor _lightColors = FlexSchemeColor(
    primary: IAppColors.primaryAction,
    primaryContainer: IAppColors.primaryContainer,
    secondary: IAppColors.primaryHover,
    secondaryContainer: IAppColors.border,
    tertiary: IAppColors.tertiary,
    tertiaryContainer: IAppColors.infoBg,
    error: IAppColors.error,
  );

  static const FlexSchemeColor _darkColors = FlexSchemeColor(
    primary: IAppColors.darkPrimary,
    primaryContainer: IAppColors.primaryAction,
    secondary: IAppColors.darkSecondary,
    secondaryContainer: IAppColors.darkSecondaryContainer,
    tertiary: IAppColors.darkTertiary,
    tertiaryContainer: IAppColors.darkTertiaryContainer,
    error: IAppColors.darkError,
  );

  static const FlexSubThemesData _subThemes = FlexSubThemesData(
    defaultRadius: 12,
    inputDecoratorRadius: 8,
    inputDecoratorIsFilled: true,
    inputDecoratorBorderType: FlexInputBorderType.outline,
    chipRadius: 24,
    cardRadius: 12,
    dialogRadius: 16,
    bottomSheetRadius: 16,
    filledButtonRadius: 12,
    outlinedButtonRadius: 12,
    textButtonRadius: 12,
    interactionEffects: true,
    tintedDisabledControls: true,
  );

  static TextTheme _buildTextTheme() {
    return const TextTheme(
      // Títulos e Headlines com Oswald
      displayLarge: TextStyle(
        fontFamily: fontOswald,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
      ),
      displayMedium: TextStyle(
        fontFamily: fontOswald,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
      ),
      displaySmall: TextStyle(
        fontFamily: fontOswald,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.0,
      ),
      headlineLarge: TextStyle(
        fontFamily: fontOswald,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.25,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontOswald,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.0,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontOswald,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.0,
      ),
      titleLarge: TextStyle(
        fontFamily: fontOswald,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
      ),
      // Corpo e rótulos com Roboto Condensed
      titleMedium: TextStyle(
        fontFamily: fontBody,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
      ),
      titleSmall: TextStyle(
        fontFamily: fontBody,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontBody,
        fontWeight: FontWeight.normal,
        letterSpacing: 0.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontBody,
        fontWeight: FontWeight.normal,
        letterSpacing: 0.25,
      ),
      bodySmall: TextStyle(
        fontFamily: fontBody,
        fontWeight: FontWeight.normal,
        letterSpacing: 0.4,
      ),
      labelLarge: TextStyle(
        fontFamily: fontBody,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
      labelMedium: TextStyle(
        fontFamily: fontBody,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
      labelSmall: TextStyle(
        fontFamily: fontBody,
        fontWeight: FontWeight.normal,
        letterSpacing: 0.5,
      ),
    );
  }

  /// Tema claro canônico (Styleguide v2.1 — Warm Surface + Deep Petrol Green).
  static ThemeData get light => FlexThemeData.light(
    colors: _lightColors,
    scaffoldBackground: IAppColors.surface,
    surface: IAppColors.surfaceCard,
    fontFamily: fontBody,
    textTheme: _buildTextTheme(),
    subThemesData: _subThemes,
    keyColors: const FlexKeyColors(
      useSecondary: true,
      keepPrimary: true,
    ),
    useMaterial3: true,
  ).copyWith(extensions: [_serviceTrackColors]);

  /// Tema escuro harmônico derivado do mesmo seed Deep Petrol Green.
  static ThemeData get dark => FlexThemeData.dark(
    colors: _darkColors,
    fontFamily: fontBody,
    textTheme: _buildTextTheme(),
    subThemesData: _subThemes,
    keyColors: const FlexKeyColors(
      useSecondary: true,
      keepPrimary: true,
    ),
    useMaterial3: true,
  ).copyWith(extensions: [_serviceTrackColors]);

  static const AppThemePalette _palette = AppThemePalette(
    primaryAction: IAppColors.primaryAction,
    primaryHover: IAppColors.primaryHover,
    primaryContainer: IAppColors.primaryContainer,
    tertiary: IAppColors.tertiary,
    surface: IAppColors.surface,
    surfaceCard: IAppColors.surfaceCard,
    border: IAppColors.border,
    gray900: IAppColors.gray900,
    gray700: IAppColors.gray700,
    gray500: IAppColors.gray500,
    gray100: IAppColors.gray100,
    successBg: IAppColors.successBg,
    successBorder: IAppColors.successBorder,
    successText: IAppColors.successText,
    infoBg: IAppColors.infoBg,
    infoBorder: IAppColors.infoBorder,
    infoText: IAppColors.infoText,
    warningBg: IAppColors.warningBg,
    warningBorder: IAppColors.warningBorder,
    warningText: IAppColors.warningText,
    errorBg: IAppColors.errorBg,
    errorBorder: IAppColors.errorBorder,
    error: IAppColors.error,
  );

  static const ServiceTrackColors _serviceTrackColors = ServiceTrackColors(
    palette: _palette,
  );
}

/// App-owned adapter that maps the neutral palette contract to AppColors.
@immutable
final class AppThemePalette implements IServiceTrackPalette {
  const AppThemePalette({
    required this.primaryAction,
    required this.primaryHover,
    required this.primaryContainer,
    required this.tertiary,
    required this.surface,
    required this.surfaceCard,
    required this.border,
    required this.gray900,
    required this.gray700,
    required this.gray500,
    required this.gray100,
    required this.successBg,
    required this.successBorder,
    required this.successText,
    required this.infoBg,
    required this.infoBorder,
    required this.infoText,
    required this.warningBg,
    required this.warningBorder,
    required this.warningText,
    required this.errorBg,
    required this.errorBorder,
    required this.error,
  });

  @override
  final Color primaryAction;
  @override
  final Color primaryHover;
  @override
  final Color primaryContainer;
  @override
  final Color tertiary;
  @override
  final Color surface;
  @override
  final Color surfaceCard;
  @override
  final Color border;
  @override
  final Color gray900;
  @override
  final Color gray700;
  @override
  final Color gray500;
  @override
  final Color gray100;
  @override
  final Color successBg;
  @override
  final Color successBorder;
  @override
  final Color successText;
  @override
  final Color infoBg;
  @override
  final Color infoBorder;
  @override
  final Color infoText;
  @override
  final Color warningBg;
  @override
  final Color warningBorder;
  @override
  final Color warningText;
  @override
  final Color errorBg;
  @override
  final Color errorBorder;
  @override
  final Color error;

  @override
  AppThemePalette lerp(IServiceTrackPalette other, double t) => AppThemePalette(
    primaryAction: Color.lerp(primaryAction, other.primaryAction, t)!,
    primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
    primaryContainer: Color.lerp(primaryContainer, other.primaryContainer, t)!,
    tertiary: Color.lerp(tertiary, other.tertiary, t)!,
    surface: Color.lerp(surface, other.surface, t)!,
    surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
    border: Color.lerp(border, other.border, t)!,
    gray900: Color.lerp(gray900, other.gray900, t)!,
    gray700: Color.lerp(gray700, other.gray700, t)!,
    gray500: Color.lerp(gray500, other.gray500, t)!,
    gray100: Color.lerp(gray100, other.gray100, t)!,
    successBg: Color.lerp(successBg, other.successBg, t)!,
    successBorder: Color.lerp(successBorder, other.successBorder, t)!,
    successText: Color.lerp(successText, other.successText, t)!,
    infoBg: Color.lerp(infoBg, other.infoBg, t)!,
    infoBorder: Color.lerp(infoBorder, other.infoBorder, t)!,
    infoText: Color.lerp(infoText, other.infoText, t)!,
    warningBg: Color.lerp(warningBg, other.warningBg, t)!,
    warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
    warningText: Color.lerp(warningText, other.warningText, t)!,
    errorBg: Color.lerp(errorBg, other.errorBg, t)!,
    errorBorder: Color.lerp(errorBorder, other.errorBorder, t)!,
    error: Color.lerp(error, other.error, t)!,
  );
}
