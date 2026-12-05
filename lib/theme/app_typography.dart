import 'package:flutter/material.dart';

class AppTypography extends ThemeExtension<AppTypography> {
  final TextStyle monoMicro;
  final TextStyle monoSmall;
  final TextStyle monoMedium;
  final TextStyle monoLarge;

  const AppTypography({
    required this.monoMicro,
    required this.monoSmall,
    required this.monoMedium,
    required this.monoLarge,
  });

  @override
  AppTypography copyWith({
    TextStyle? monoMicro,
    TextStyle? monoSmall,
    TextStyle? monoMedium,
    TextStyle? monoLarge,
  }) {
    return AppTypography(
      monoMicro: monoMicro ?? this.monoMicro,
      monoSmall: monoSmall ?? this.monoSmall,
      monoMedium: monoMedium ?? this.monoMedium,
      monoLarge: monoLarge ?? this.monoLarge,
    );
  }

  @override
  AppTypography lerp(ThemeExtension<AppTypography>? other, double t) {
    if (other is! AppTypography) return this;
    return AppTypography(
      monoMicro: TextStyle.lerp(monoMicro, other.monoMicro, t)!,
      monoSmall: TextStyle.lerp(monoSmall, other.monoSmall, t)!,
      monoMedium: TextStyle.lerp(monoMedium, other.monoMedium, t)!,
      monoLarge: TextStyle.lerp(monoLarge, other.monoLarge, t)!,
    );
  }
}

extension AppTypographyTheme on BuildContext {
  AppTypography get typography => Theme.of(this).extension<AppTypography>()!;
}
