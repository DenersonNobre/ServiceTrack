import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_track/app/theme/app_colors.dart';
import 'package:service_track/core/ui/service_track_colors.dart';
import 'package:service_track/app/theme/app_theme.dart';

void main() {
  group('ServiceTrackColors', () {
    test('copyWith preserves palette and lerp interpolates its color', () {
      const firstPalette = _TestPalette(Colors.black);
      const secondPalette = _TestPalette(Colors.white);
      const first = ServiceTrackColors(palette: firstPalette);
      const second = ServiceTrackColors(palette: secondPalette);

      expect(identical(first.copyWith().palette, firstPalette), isTrue);
      expect(
        first.copyWith(palette: secondPalette).palette.primaryAction,
        Colors.white,
      );
      expect(
        first.lerp(second, 0.5).palette.primaryAction,
        Color.lerp(Colors.black, Colors.white, 0.5),
      );
    });

    testWidgets('BuildContext reads the palette registered in ThemeData', (
      tester,
    ) async {
      const palette = _TestPalette(Colors.teal);
      const extension = ServiceTrackColors(palette: palette);
      Color? resolvedColor;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: [extension]),
          home: Builder(
            builder: (context) {
              resolvedColor = context.serviceTrackColors.primaryAction;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedColor, palette.primaryAction);
    });
  });

  group('AppTheme (flex_color_scheme — Styleguide v2.1)', () {
    test('light preserva Deep Petrol Green (#115E59) e surface (#FBF9F5)', () {
      final theme = IAppTheme.light;
      expect(theme.brightness, Brightness.light);
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, IAppColors.primaryAction);
      expect(theme.scaffoldBackgroundColor, IAppColors.surface);
      final tokens = theme.extension<ServiceTrackColors>();
      expect(tokens, isNotNull);
      expect(tokens!.palette.primaryAction, IAppColors.primaryAction);
      expect(tokens.palette.surface, IAppColors.surface);
      expect(theme.textTheme.bodyMedium?.fontFamily, IAppTheme.fontBody);
      expect(theme.textTheme.titleLarge?.fontFamily, IAppTheme.fontOswald);
    });

    test('dark gera tema escuro Material 3 valido', () {
      final theme = IAppTheme.dark;
      expect(theme.brightness, Brightness.dark);
      expect(theme.useMaterial3, isTrue);
      expect(theme.extension<ServiceTrackColors>(), isNotNull);
    });
  });
}

final class _TestPalette implements IServiceTrackPalette {
  const _TestPalette(this.color);

  final Color color;

  @override
  Color get primaryAction => color;
  @override
  Color get primaryHover => color;
  @override
  Color get primaryContainer => color;
  @override
  Color get tertiary => color;
  @override
  Color get surface => color;
  @override
  Color get surfaceCard => color;
  @override
  Color get border => color;
  @override
  Color get gray900 => color;
  @override
  Color get gray700 => color;
  @override
  Color get gray500 => color;
  @override
  Color get gray100 => color;
  @override
  Color get successBg => color;
  @override
  Color get successBorder => color;
  @override
  Color get successText => color;
  @override
  Color get infoBg => color;
  @override
  Color get infoBorder => color;
  @override
  Color get infoText => color;
  @override
  Color get warningBg => color;
  @override
  Color get warningBorder => color;
  @override
  Color get warningText => color;
  @override
  Color get errorBg => color;
  @override
  Color get errorBorder => color;
  @override
  Color get error => color;

  @override
  _TestPalette lerp(IServiceTrackPalette other, double t) =>
      _TestPalette(Color.lerp(color, other.primaryAction, t)!);
}
