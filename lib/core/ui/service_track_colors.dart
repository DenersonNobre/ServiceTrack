import 'package:flutter/material.dart';

/// Neutral color contract implemented by the application theme.
abstract interface class IServiceTrackPalette {
  Color get primaryAction;
  Color get primaryHover;
  Color get primaryContainer;
  Color get tertiary;
  Color get surface;
  Color get surfaceCard;
  Color get border;
  Color get gray900;
  Color get gray700;
  Color get gray500;
  Color get gray100;
  Color get successBg;
  Color get successBorder;
  Color get successText;
  Color get infoBg;
  Color get infoBorder;
  Color get infoText;
  Color get warningBg;
  Color get warningBorder;
  Color get warningText;
  Color get errorBg;
  Color get errorBorder;
  Color get error;

  IServiceTrackPalette lerp(IServiceTrackPalette other, double t);
}

/// Carries the active ServiceTrack palette through Flutter's theme system.
@immutable
final class ServiceTrackColors extends ThemeExtension<ServiceTrackColors> {
  const ServiceTrackColors({required this.palette});

  final IServiceTrackPalette palette;

  @override
  ServiceTrackColors copyWith({IServiceTrackPalette? palette}) =>
      ServiceTrackColors(palette: palette ?? this.palette);

  @override
  ServiceTrackColors lerp(covariant ServiceTrackColors? other, double t) {
    if (other == null) return this;
    return ServiceTrackColors(palette: palette.lerp(other.palette, t));
  }
}

/// Typed access to the active palette from widgets.
extension ServiceTrackColorContext on BuildContext {
  IServiceTrackPalette get serviceTrackColors =>
      Theme.of(this).extension<ServiceTrackColors>()!.palette;
}
