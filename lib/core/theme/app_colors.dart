import 'package:material_ui/material_ui.dart';

/// Core brand constants inspired by the Midnight Navy-Black & Burnt Orange
/// Saudi fintech visual identity, supporting both Dark and Light themes.
abstract final class AppColors {
  // Signature Burnt Orange Brand Palette (matched to reference identity)
  static const Color primaryOrange = Color(0xFFE85D1A);
  static const Color primaryOrangeLight = Color(0xFFF37132);
  static const Color primaryOrangeDark = Color(0xFFC94B10);
  static const Color primaryOrangeSoft = Color(0xFFFFF3EC);
  static const Color primaryOrangeTint = Color(0xFFFFE4D4);

  // Secondary Warm Amber Accent
  static const Color warmAmber = Color(0xFFF59E0B);
  static const Color warmAmberSoft = Color(0xFFFEF3C7);

  // Midnight Dark Neutrals (exact tones from reference dark UI)
  static const Color midnightBg = Color(0xFF0B111E);
  static const Color midnightSurface = Color(0xFF19202D);
  static const Color midnightSurfaceElevated = Color(0xFF222A3A);
  static const Color midnightInput = Color(0xFF1E2534);
  static const Color midnightBorder = Color(0xFF2B3445);
  static const Color midnightMutedButton = Color(0xFF3A3D42);

  // Light Mode Neutrals
  static const Color lightBg = Color(0xFFF6F8FB);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFF1F4F9);
  static const Color lightBorder = Color(0xFFE2E8F0);

  // Media / 360° Viewer Dark Backdrop
  static const Color charcoalDark = Color(0xFF0B111E);
  static const Color charcoalLight = Color(0xFF19202D);

  // Semantic Status Colors
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color successSoftDark = Color(0xFF132E22);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color warningSoftDark = Color(0xFF332613);
  static const Color error = Color(0xFFEF4444);
  static const Color errorSoft = Color(0xFFFEE2E2);
  static const Color errorSoftDark = Color(0xFF3A1B20);

  // Static Light Defaults (prefer `context.appColors` inside widgets)
  static const Color scaffoldBackground = lightBg;
  static const Color surfaceMuted = lightSurfaceMuted;
  static const Color border = lightBorder;
  static const Color divider = lightBorder;
  static const Color textPrimary = Color(0xFF0B111E);
  static const Color textSecondary = Color(0xFF525E75);
  static const Color textMuted = Color(0xFF8B95A7);
  static const Color cardShadow = Color(0x120B111E);
}

/// Adaptive ThemeExtension exposing semantic colors that automatically switch
/// between Dark Mode (Midnight `#0B111E` + `#19202D` + Burnt Orange `#E85D1A`)
/// and Light Mode (`#F6F8FB` + `#FFFFFF` + Burnt Orange `#E85D1A`).
@immutable
class AppColorPalette extends ThemeExtension<AppColorPalette> {
  const AppColorPalette({
    required this.scaffold,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.inputFill,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.primarySoft,
    required this.primaryTint,
    required this.amberSoft,
    required this.successSoft,
    required this.errorSoft,
    required this.cardShadow,
    required this.disabledSurface,
  });

  final Color scaffold;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color inputFill;
  final Color border;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color primarySoft;
  final Color primaryTint;
  final Color amberSoft;
  final Color successSoft;
  final Color errorSoft;
  final Color cardShadow;
  final Color disabledSurface;

  static const AppColorPalette dark = AppColorPalette(
    scaffold: AppColors.midnightBg,
    surface: AppColors.midnightSurface,
    surfaceElevated: AppColors.midnightSurfaceElevated,
    surfaceMuted: AppColors.midnightInput,
    inputFill: AppColors.midnightInput,
    border: AppColors.midnightBorder,
    divider: Color(0xFF252E3F),
    textPrimary: Colors.white,
    textSecondary: Color(0xFFA0A9BA),
    textMuted: Color(0xFF6E788B),
    primary: AppColors.primaryOrange,
    primaryLight: AppColors.primaryOrangeLight,
    primaryDark: AppColors.primaryOrangeDark,
    primarySoft: Color(0xFF2E1D16),
    primaryTint: Color(0xFF3E2317),
    amberSoft: AppColors.warningSoftDark,
    successSoft: AppColors.successSoftDark,
    errorSoft: AppColors.errorSoftDark,
    cardShadow: Color(0x38000000),
    disabledSurface: AppColors.midnightMutedButton,
  );

  static const AppColorPalette light = AppColorPalette(
    scaffold: AppColors.lightBg,
    surface: AppColors.surfaceWhite,
    surfaceElevated: AppColors.surfaceWhite,
    surfaceMuted: AppColors.lightSurfaceMuted,
    inputFill: AppColors.surfaceWhite,
    border: AppColors.lightBorder,
    divider: AppColors.lightBorder,
    textPrimary: Color(0xFF0B111E),
    textSecondary: Color(0xFF525E75),
    textMuted: Color(0xFF8B95A7),
    primary: AppColors.primaryOrange,
    primaryLight: AppColors.primaryOrangeLight,
    primaryDark: AppColors.primaryOrangeDark,
    primarySoft: AppColors.primaryOrangeSoft,
    primaryTint: AppColors.primaryOrangeTint,
    amberSoft: AppColors.warmAmberSoft,
    successSoft: AppColors.successSoft,
    errorSoft: AppColors.errorSoft,
    cardShadow: Color(0x100B111E),
    disabledSurface: Color(0xFFE2E8F0),
  );

  @override
  AppColorPalette copyWith({
    Color? scaffold,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceMuted,
    Color? inputFill,
    Color? border,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? primaryLight,
    Color? primaryDark,
    Color? primarySoft,
    Color? primaryTint,
    Color? amberSoft,
    Color? successSoft,
    Color? errorSoft,
    Color? cardShadow,
    Color? disabledSurface,
  }) {
    return AppColorPalette(
      scaffold: scaffold ?? this.scaffold,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      inputFill: inputFill ?? this.inputFill,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryDark: primaryDark ?? this.primaryDark,
      primarySoft: primarySoft ?? this.primarySoft,
      primaryTint: primaryTint ?? this.primaryTint,
      amberSoft: amberSoft ?? this.amberSoft,
      successSoft: successSoft ?? this.successSoft,
      errorSoft: errorSoft ?? this.errorSoft,
      cardShadow: cardShadow ?? this.cardShadow,
      disabledSurface: disabledSurface ?? this.disabledSurface,
    );
  }

  @override
  AppColorPalette lerp(ThemeExtension<AppColorPalette>? other, double t) {
    if (other is! AppColorPalette) return this;
    return AppColorPalette(
      scaffold: Color.lerp(scaffold, other.scaffold, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      primaryTint: Color.lerp(primaryTint, other.primaryTint, t)!,
      amberSoft: Color.lerp(amberSoft, other.amberSoft, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      errorSoft: Color.lerp(errorSoft, other.errorSoft, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      disabledSurface: Color.lerp(disabledSurface, other.disabledSurface, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColorPalette get appColors =>
      Theme.of(this).extension<AppColorPalette>() ?? AppColorPalette.dark;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
