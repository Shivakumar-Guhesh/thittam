import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_animations.dart';
import 'app_colors.dart';
import 'app_sizes.dart';
import 'app_typography.dart';

class AppTheme {
  static ThemeData build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final Color canvasColor = isDark
        ? AppColors.darkCanvas
        : AppColors.lightCanvas;
    final Color surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final Color elevatedColor = isDark
        ? AppColors.darkElevated
        : AppColors.lightElevated;
    final Color subtleColor = isDark
        ? AppColors.darkSubtle
        : AppColors.lightSubtle;

    final Color textPrimary = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;
    final Color textSecondary = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final Color textMuted = isDark
        ? AppColors.textMutedDark
        : AppColors.textMutedLight;

    final Color errorColor = isDark
        ? AppColors.darkError
        : AppColors.lightError;
    final Color onErrorColor = isDark
        ? AppColors.onErrorDark
        : AppColors.onErrorLight;
    final Color successColor = isDark
        ? AppColors.darkSuccess
        : AppColors.lightSuccess;
    final Color successContainer = isDark
        ? AppColors.darkSuccessContainer
        : AppColors.lightSuccessContainer;

    final Color cursorColor = isDark ? AppColors.primary : textPrimary;
    final Color selectionHighlightColor = isDark
        ? AppColors.primary.withValues(alpha: 0.25)
        : AppColors.statusTodo.withValues(alpha: 0.22);
    final Color selectionHandleColor = isDark
        ? AppColors.primary
        : AppColors.statusTodo;

    TextStyle mono(
      double size, {
      FontWeight weight = FontWeight.w500,
      Color? color,
    }) {
      return GoogleFonts.jetBrainsMono(
        fontSize: size,
        fontWeight: weight,
        color: color ?? textPrimary,
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: canvasColor,
      fontFamily: GoogleFonts.inter().fontFamily,

      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: cursorColor,
      ),

      textSelectionTheme: TextSelectionThemeData(
        cursorColor: cursorColor,
        selectionColor: selectionHighlightColor,
        selectionHandleColor: selectionHandleColor,
      ),

      extensions: [
        ThittamColors(
          canvas: canvasColor,
          surface: surfaceColor,
          elevated: elevatedColor,
          subtle: subtleColor,
          uniformBorder: AppColors.uniformBorder,
          uniformBorderHover: AppColors.uniformBorderHover,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          textMuted: textMuted,
        ),
        SemanticColors(
          success: successColor,
          successContainer: successContainer,
        ),
        AppTypography(
          monoMicro: mono(AppSizes.fontMicro, color: textSecondary),
          monoSmall: mono(AppSizes.fontXXSmall, color: textSecondary),
          monoMedium: mono(AppSizes.fontXSmall, color: textPrimary),
          monoLarge: mono(AppSizes.fontXLarge, weight: FontWeight.w700),
        ),
      ],

      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        secondary: AppColors.statusInProgress,
        onSecondary: Colors.white,
        error: errorColor,
        onError: onErrorColor,
        surface: surfaceColor,
        onSurface: textPrimary,
        outline: AppColors.uniformBorder,
        onSurfaceVariant: textSecondary,
        surfaceContainerHighest: elevatedColor,
        errorContainer: isDark
            ? AppColors.darkErrorContainer
            : AppColors.lightErrorContainer,
      ),

      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: isDark ? AppColors.splashDark : AppColors.splashLight,
      dividerColor: AppColors.uniformBorder,

      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
        },
      ),

      expansionTileTheme: const ExpansionTileThemeData(
        expansionAnimationStyle: AnimationStyle(
          curve: AppAnimations.curveMain,
          duration: AppAnimations.durationMedium,
        ),
      ),

      datePickerTheme: DatePickerThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: elevatedColor,
        headerForegroundColor: textPrimary,
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? AppColors.onPrimary : Colors.white;
          }
          if (states.contains(WidgetState.disabled)) return textMuted;
          return textPrimary;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? AppColors.primary : textPrimary;
          }
          return null;
        }),
        todayForegroundColor: WidgetStateProperty.all(
          isDark ? AppColors.primary : AppColors.statusTodo,
        ),
        todayBorder: BorderSide(
          color: isDark ? AppColors.primary : AppColors.statusTodo,
        ),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: textPrimary,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: textSecondary),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: surfaceColor,
        elevation: AppSizes.elevationMin,
        scrolledUnderElevation: AppSizes.elevationMin,
        centerTitle: false,
        shape: const Border(
          bottom: BorderSide(
            color: AppColors.uniformBorder,
            width: AppSizes.borderSmall,
          ),
        ),
        titleTextStyle: GoogleFonts.inter(
          color: textPrimary,
          fontSize: AppSizes.fontMedium,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: textPrimary, size: AppSizes.iconMedium),
      ),

      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: AppSizes.elevationMin,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
          side: const BorderSide(
            color: AppColors.uniformBorder,
            width: AppSizes.borderSmall,
          ),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        elevation: AppSizes.elevationLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
          side: const BorderSide(color: AppColors.uniformBorder),
        ),
        titleTextStyle: GoogleFonts.inter(
          color: textPrimary,
          fontSize: AppSizes.fontSmall,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: GoogleFonts.inter(
          color: textSecondary,
          fontSize: AppSizes.fontXSmall,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: AppSizes.elevationMin,
          minimumSize: const Size(0, AppSizes.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spaceMedium,
            vertical: AppSizes.spaceXSmall,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          ),
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: AppSizes.fontXSmall,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              foregroundColor: textPrimary,
              backgroundColor: surfaceColor,
              side: const BorderSide(
                color: AppColors.uniformBorder,
                width: AppSizes.borderSmall,
              ),
              minimumSize: const Size(0, AppSizes.buttonHeight),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spaceSmall,
                vertical: AppSizes.spaceXSmall,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              ),
              textStyle: GoogleFonts.inter(
                fontWeight: FontWeight.w500,
                fontSize: AppSizes.fontXSmall,
              ),
            ).copyWith(
              overlayColor: WidgetStateProperty.all(
                isDark ? AppColors.splashDark : AppColors.splashLight,
              ),
            ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: textSecondary,
          minimumSize: const Size(0, AppSizes.buttonHeightSmall),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          ),
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w500,
            fontSize: AppSizes.fontXSmall,
          ),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: textSecondary,
          hoverColor: isDark ? AppColors.splashDark : AppColors.splashLight,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: elevatedColor,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spaceSmall,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          borderSide: const BorderSide(color: AppColors.uniformBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          borderSide: const BorderSide(color: AppColors.uniformBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          borderSide: const BorderSide(
            color: AppColors.uniformBorderHover,
            width: AppSizes.borderMedium,
          ),
        ),
        hintStyle: GoogleFonts.inter(
          color: textMuted,
          fontSize: AppSizes.fontXSmall,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          borderSide: BorderSide(color: errorColor),
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
        ),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.onPrimary),
        side: const BorderSide(
          color: AppColors.uniformBorderHover,
          width: AppSizes.borderMedium,
        ),
      ),

      textTheme: TextTheme(
        headlineLarge: GoogleFonts.inter(
          color: textPrimary,
          fontSize: AppSizes.fontLarge,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleMedium: GoogleFonts.inter(
          color: textPrimary,
          fontSize: AppSizes.fontSmall,
          fontWeight: FontWeight.w600,
        ),
        titleSmall: GoogleFonts.inter(
          color: textPrimary,
          fontSize: AppSizes.fontXSmall,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: GoogleFonts.inter(
          color: textPrimary,
          fontSize: AppSizes.fontXSmall,
        ),
        bodySmall: GoogleFonts.inter(
          color: textSecondary,
          fontSize: AppSizes.fontXXSmall,
        ),
        labelSmall: GoogleFonts.inter(
          color: textMuted,
          fontSize: AppSizes.fontMicro,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class ThittamColors extends ThemeExtension<ThittamColors> {
  final Color canvas;
  final Color surface;
  final Color elevated;
  final Color subtle;
  final Color uniformBorder;
  final Color uniformBorderHover;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  const ThittamColors({
    required this.canvas,
    required this.surface,
    required this.elevated,
    required this.subtle,
    required this.uniformBorder,
    required this.uniformBorderHover,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });

  @override
  ThittamColors copyWith({
    Color? canvas,
    Color? surface,
    Color? elevated,
    Color? subtle,
    Color? uniformBorder,
    Color? uniformBorderHover,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
  }) {
    return ThittamColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      elevated: elevated ?? this.elevated,
      subtle: subtle ?? this.subtle,
      uniformBorder: uniformBorder ?? this.uniformBorder,
      uniformBorderHover: uniformBorderHover ?? this.uniformBorderHover,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  ThittamColors lerp(ThemeExtension<ThittamColors>? other, double t) {
    if (other is! ThittamColors) return this;
    return ThittamColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      subtle: Color.lerp(subtle, other.subtle, t)!,
      uniformBorder: Color.lerp(uniformBorder, other.uniformBorder, t)!,
      uniformBorderHover: Color.lerp(
        uniformBorderHover,
        other.uniformBorderHover,
        t,
      )!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}

class SemanticColors extends ThemeExtension<SemanticColors> {
  final Color success;
  final Color successContainer;

  const SemanticColors({required this.success, required this.successContainer});

  @override
  SemanticColors copyWith({Color? success, Color? successContainer}) =>
      SemanticColors(
        success: success ?? this.success,
        successContainer: successContainer ?? this.successContainer,
      );

  @override
  SemanticColors lerp(ThemeExtension<SemanticColors>? other, double t) {
    if (other is! SemanticColors) return this;
    return SemanticColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
    );
  }
}

extension ThittamThemeContext on BuildContext {
  ThittamColors get thittamColors => Theme.of(this).extension<ThittamColors>()!;
  SemanticColors get semanticColors =>
      Theme.of(this).extension<SemanticColors>()!;
}
