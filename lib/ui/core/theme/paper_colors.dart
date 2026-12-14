import 'package:material_ui/material_ui.dart';

/// Centralized color tokens for Paper Notes (Light and Dark modes).
///
/// Surface, border, fold, and accent tokens come directly from DESIGN.md,
/// while text tokens are calibrated to meet WCAG AA contrast (>= 4.5:1).
@immutable
class PaperColors extends ThemeExtension<PaperColors> {
  const PaperColors({
    required this.background,
    required this.paperSurface,
    required this.paperSecondary,
    required this.primary,
    required this.primaryAction,
    required this.onPrimaryAction,
    required this.primaryText,
    required this.primarySoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.paperFold,
    required this.paperFoldBack,
    required this.paperShadow,
    required this.ruledLine,
    required this.success,
    required this.successText,
    required this.warning,
    required this.warningText,
    required this.danger,
    required this.dangerText,
    required this.starGold,
    required this.paperTints,
  });

  final Color background;
  final Color paperSurface;
  final Color paperSecondary;
  final Color primary;
  final Color primaryAction;
  final Color onPrimaryAction;
  final Color primaryText;
  final Color primarySoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color paperFold;
  final Color paperFoldBack;
  final Color paperShadow;
  final Color ruledLine;
  final Color success;
  final Color successText;
  final Color warning;
  final Color warningText;
  final Color danger;
  final Color dangerText;
  final Color starGold;
  final List<Color> paperTints;

  static const PaperColors light = PaperColors(
    background: Color(0xFFF7F4F8),
    paperSurface: Color(0xFFFFFDF9),
    paperSecondary: Color(0xFFF8F2EB),
    primary: Color(0xFF8171DF),
    primaryAction: Color(0xFF6A58CA),
    onPrimaryAction: Color(0xFFFFFFFF),
    primaryText: Color(0xFF5D4BC2),
    primarySoft: Color(0xFFE9E3FF),
    textPrimary: Color(0xFF29263A),
    textSecondary: Color(0xFF686275),
    border: Color(0xFFEAE4E9),
    paperFold: Color(0xFFE8DED4),
    paperFoldBack: Color(0xFFDDD0C3),
    paperShadow: Color(0x1629263A),
    ruledLine: Color(0xFFEBE4DC),
    success: Color(0xFF75B99A),
    successText: Color(0xFF286A4D),
    warning: Color(0xFFE8B76F),
    warningText: Color(0xFF7A5212),
    danger: Color(0xFFDF818A),
    dangerText: Color(0xFF9E3743),
    starGold: Color(0xFFE6B138),
    paperTints: <Color>[
      Color(0xFFFFFDF9), // Classic Cream
      Color(0xFFF8F2EB), // Warm Linen
      Color(0xFFF5F2FC), // Soft Lavender Sheet
      Color(0xFFF4F8F4), // Sage Stationery
      Color(0xFFFDF6EE), // Apricot Parchment
      Color(0xFFF3F6FA), // Mist Blue Paper
    ],
  );

  static const PaperColors dark = PaperColors(
    background: Color(0xFF171721),
    paperSurface: Color(0xFF252532),
    paperSecondary: Color(0xFF302D3B),
    primary: Color(0xFFA89AFB),
    primaryAction: Color(0xFFA89AFB),
    onPrimaryAction: Color(0xFF171721),
    primaryText: Color(0xFFA89AFB),
    primarySoft: Color(0xFF39334F),
    textPrimary: Color(0xFFF5F2FA),
    textSecondary: Color(0xFFAAA5B8),
    border: Color(0xFF393747),
    paperFold: Color(0xFF454052),
    paperFoldBack: Color(0xFF3A3546),
    paperShadow: Color(0x5508070E),
    ruledLine: Color(0xFF343141),
    success: Color(0xFF83C6A6),
    successText: Color(0xFF83C6A6),
    warning: Color(0xFFE8C080),
    warningText: Color(0xFFE8C080),
    danger: Color(0xFFE99199),
    dangerText: Color(0xFFE99199),
    starGold: Color(0xFFF4C95D),
    paperTints: <Color>[
      Color(0xFF252532), // Night Paper
      Color(0xFF2C2937), // Warm Charcoal
      Color(0xFF2B283D), // Deep Lavender Sheet
      Color(0xFF242D2B), // Deep Sage Sheet
      Color(0xFF312B28), // Espresso Parchment
      Color(0xFF252B36), // Slate Ink Sheet
    ],
  );

  /// Returns a cohesive paper sheet color for a stored `colorId`.
  Color paperColorForId(int colorId) {
    if (paperTints.isEmpty) return paperSurface;
    return paperTints[colorId.abs() % paperTints.length];
  }

  /// Computes a harmonizing folded-corner tint for a given paper surface color.
  Color foldColorForSurface(Color surface, Brightness brightness) {
    if (surface == paperSurface) return paperFold;
    return Color.lerp(
          surface,
          brightness == Brightness.light
              ? const Color(0xFFBFB1A3)
              : const Color(0xFF5D576E),
          brightness == Brightness.light ? 0.28 : 0.34,
        ) ??
        paperFold;
  }

  /// Computes the back-of-paper shade visible as the corner lifts.
  Color foldBackColorForSurface(Color surface, Brightness brightness) {
    if (surface == paperSurface) return paperFoldBack;
    return Color.lerp(
          surface,
          brightness == Brightness.light
              ? const Color(0xFFA69688)
              : const Color(0xFF4B4559),
          brightness == Brightness.light ? 0.36 : 0.42,
        ) ??
        paperFoldBack;
  }

  static PaperColors of(BuildContext context) {
    return Theme.of(context).extension<PaperColors>() ?? PaperColors.light;
  }

  @override
  PaperColors copyWith({
    Color? background,
    Color? paperSurface,
    Color? paperSecondary,
    Color? primary,
    Color? primaryAction,
    Color? onPrimaryAction,
    Color? primaryText,
    Color? primarySoft,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? paperFold,
    Color? paperFoldBack,
    Color? paperShadow,
    Color? ruledLine,
    Color? success,
    Color? successText,
    Color? warning,
    Color? warningText,
    Color? danger,
    Color? dangerText,
    Color? starGold,
    List<Color>? paperTints,
  }) {
    return PaperColors(
      background: background ?? this.background,
      paperSurface: paperSurface ?? this.paperSurface,
      paperSecondary: paperSecondary ?? this.paperSecondary,
      primary: primary ?? this.primary,
      primaryAction: primaryAction ?? this.primaryAction,
      onPrimaryAction: onPrimaryAction ?? this.onPrimaryAction,
      primaryText: primaryText ?? this.primaryText,
      primarySoft: primarySoft ?? this.primarySoft,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      paperFold: paperFold ?? this.paperFold,
      paperFoldBack: paperFoldBack ?? this.paperFoldBack,
      paperShadow: paperShadow ?? this.paperShadow,
      ruledLine: ruledLine ?? this.ruledLine,
      success: success ?? this.success,
      successText: successText ?? this.successText,
      warning: warning ?? this.warning,
      warningText: warningText ?? this.warningText,
      danger: danger ?? this.danger,
      dangerText: dangerText ?? this.dangerText,
      starGold: starGold ?? this.starGold,
      paperTints: paperTints ?? this.paperTints,
    );
  }

  @override
  PaperColors lerp(ThemeExtension<PaperColors>? other, double t) {
    if (other is! PaperColors) return this;
    return PaperColors(
      background: Color.lerp(background, other.background, t)!,
      paperSurface: Color.lerp(paperSurface, other.paperSurface, t)!,
      paperSecondary: Color.lerp(paperSecondary, other.paperSecondary, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryAction: Color.lerp(primaryAction, other.primaryAction, t)!,
      onPrimaryAction: Color.lerp(onPrimaryAction, other.onPrimaryAction, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      paperFold: Color.lerp(paperFold, other.paperFold, t)!,
      paperFoldBack: Color.lerp(paperFoldBack, other.paperFoldBack, t)!,
      paperShadow: Color.lerp(paperShadow, other.paperShadow, t)!,
      ruledLine: Color.lerp(ruledLine, other.ruledLine, t)!,
      success: Color.lerp(success, other.success, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningText: Color.lerp(warningText, other.warningText, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerText: Color.lerp(dangerText, other.dangerText, t)!,
      starGold: Color.lerp(starGold, other.starGold, t)!,
      paperTints: t < 0.5 ? paperTints : other.paperTints,
    );
  }
}
