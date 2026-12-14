import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';

/// Typography hierarchy built on Plus Jakarta Sans for warm, legible editorial notes.
class PaperTypography {
  const PaperTypography._();

  static TextStyle mainHeading(Color color) => GoogleFonts.kalam(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.3,
        color: color,
      );

  static TextStyle handwrittenSubtitle(Color color) => GoogleFonts.kalam(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.25,
        color: color,
      );

  static TextStyle sectionHeading(Color color) => GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle noteTitle(Color color) => GoogleFonts.kalam(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: color,
      );

  static TextStyle body(Color color) => GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: color,
      );

  static TextStyle caption(Color color) => GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color,
      );

  static TextStyle metadata(Color color) => GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.3,
        letterSpacing: 0.1,
        color: color,
      );

  static TextTheme textTheme(PaperColors colors) {
    final base = GoogleFonts.plusJakartaSansTextTheme();
    return base.copyWith(
      headlineLarge: mainHeading(colors.textPrimary),
      headlineMedium: sectionHeading(colors.textPrimary),
      titleLarge: sectionHeading(colors.textPrimary),
      titleMedium: noteTitle(colors.textPrimary),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      bodyLarge: body(colors.textPrimary),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: colors.textPrimary,
      ),
      bodySmall: caption(colors.textSecondary),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      labelMedium: metadata(colors.textSecondary),
      labelSmall: metadata(colors.textSecondary),
    );
  }
}
