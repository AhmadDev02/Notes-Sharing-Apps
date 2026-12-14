import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';

/// Builds consistent Light and Dark [ThemeData] for the Digital Paper Notebook.
class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(Brightness.light, PaperColors.light);
  static ThemeData dark() => _build(Brightness.dark, PaperColors.dark);

  static ThemeData _build(Brightness brightness, PaperColors colors) {
    final textTheme = PaperTypography.textTheme(colors);
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primaryAction,
      onPrimary: colors.onPrimaryAction,
      primaryContainer: colors.primarySoft,
      onPrimaryContainer: colors.textPrimary,
      secondary: colors.primary,
      onSecondary: colors.onPrimaryAction,
      secondaryContainer: colors.paperSecondary,
      onSecondaryContainer: colors.textPrimary,
      tertiary: colors.success,
      onTertiary: colors.textPrimary,
      error: colors.danger,
      onError: colors.textPrimary,
      surface: colors.paperSurface,
      onSurface: colors.textPrimary,
      surfaceContainerHighest: colors.paperSecondary,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.border,
      shadow: colors.paperShadow,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: PaperTypography.sectionHeading(colors.textPrimary),
      ),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 1,
        space: 1,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: colors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primaryAction,
          foregroundColor: colors.onPrimaryAction,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: colors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primaryText,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.paperSurface,
        hintStyle: PaperTypography.body(colors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.primaryAction, width: 1.6),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.paperSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.textPrimary,
        contentTextStyle: PaperTypography.body(colors.paperSurface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
