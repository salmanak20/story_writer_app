import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Core Palette
  static const bgPrimary = Color(0xFF0A0E17);
  static const bgSecondary = Color(0xFF111827);
  static const bgTertiary = Color(0xFF1A2236);
  static const bgCard = Color(0xB31A2236); // 70% opacity
  static const bgGlass = Color(0x801A2236); // 50% opacity
  static const bgInput = Color(0xCC0F1423); // 80% opacity

  // Accent Colors
  static const accentPrimary = Color(0xFFF59E0B);
  static const accentSecondary = Color(0xFFD97706);
  static const accentGlow = Color(0x33F59E0B);

  // Text Colors
  static const textPrimary = Color(0xFFF1F5F9);
  static const textSecondary = Color(0xFF94A3B8);
  static const textMuted = Color(0xFF64748B);
  static const textAccent = Color(0xFFFBBF24);

  // Border
  static const borderColor = Color(0x0FFFFFFF); // 6%
  static const borderHover = Color(0x1FFFFFFF); // 12%
  static const borderAccent = Color(0x4DF59E0B); // 30%

  // Status
  static const success = Color(0xFF22C55E);
  static const error = Color(0xFFEF4444);
  static const info = Color(0xFF3B82F6);

  // Shimmer
  static const shimmerBase = Color(0xFF1A2236);
  static const shimmerHighlight = Color(0xFF243049);

  /// Glassmorphism decoration for premium-looking cards.
  static BoxDecoration glassDecoration({
    double borderRadius = 16,
    Color? borderColor,
    double opacity = 0.5,
    bool elevated = true,
  }) {
    return BoxDecoration(
      color: bgTertiary.withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor ?? AppColors.borderColor),
      boxShadow: elevated
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 24,
                spreadRadius: -4,
                offset: const Offset(0, 12),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.02),
                blurRadius: 0,
                spreadRadius: 1,
                offset: const Offset(0, 1),
              ),
            ]
          : null,
    );
  }

  // Genre Colors
  static const genreFantasy = Color(0xFF8B5CF6);
  static const genreHorror = Color(0xFFEF4444);
  static const genreRomance = Color(0xFFEC4899);
  static const genreSciFi = Color(0xFF06B6D4);
  static const genreThriller = Color(0xFFF97316);
  static const genreMystery = Color(0xFF6366F1);
  static const genreComedy = Color(0xFF22C55E);
  static const genreHistorical = Color(0xFFA78BFA);
  static const genreDrama = Color(0xFFF43F5E);
  static const genreAdventure = Color(0xFF14B8A6);

  static Color genreColor(String genre) {
    switch (genre) {
      case 'Fantasy':
        return genreFantasy;
      case 'Horror':
        return genreHorror;
      case 'Romance':
        return genreRomance;
      case 'Sci-Fi':
        return genreSciFi;
      case 'Thriller':
        return genreThriller;
      case 'Mystery':
        return genreMystery;
      case 'Comedy':
        return genreComedy;
      case 'Historical':
        return genreHistorical;
      case 'Drama':
        return genreDrama;
      case 'Adventure':
        return genreAdventure;
      default:
        return accentPrimary;
    }
  }

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF59E0B), Color(0xFFEF4444), Color(0xFF8B5CF6)],
  );
}

class GenreData {
  final String name;
  final String emoji;
  final Color color;

  const GenreData(this.name, this.emoji, this.color);
}

const List<GenreData> genres = [
  GenreData('Fantasy', '🐉', AppColors.genreFantasy),
  GenreData('Horror', '👻', AppColors.genreHorror),
  GenreData('Romance', '💕', AppColors.genreRomance),
  GenreData('Sci-Fi', '🚀', AppColors.genreSciFi),
  GenreData('Thriller', '🔍', AppColors.genreThriller),
  GenreData('Mystery', '🕵️', AppColors.genreMystery),
  GenreData('Comedy', '😂', AppColors.genreComedy),
  GenreData('Historical', '⚔️', AppColors.genreHistorical),
  GenreData('Drama', '🎭', AppColors.genreDrama),
  GenreData('Adventure', '🗺️', AppColors.genreAdventure),
];

const Map<String, String> genreEmojis = {
  'Fantasy': '🐉',
  'Horror': '👻',
  'Romance': '💕',
  'Sci-Fi': '🚀',
  'Thriller': '🔍',
  'Mystery': '🕵️',
  'Comedy': '😂',
  'Historical': '⚔️',
  'Drama': '🎭',
  'Adventure': '🗺️',
};

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgPrimary,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accentPrimary,
        secondary: AppColors.accentSecondary,
        surface: AppColors.bgSecondary,
        error: AppColors.error,
        onPrimary: AppColors.bgPrimary,
        onSecondary: AppColors.bgPrimary,
        onSurface: AppColors.textPrimary,
        onError: Colors.white,
      ),
      textTheme:
          GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.playfairDisplay(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          height: 1.1,
        ),
        displayMedium: GoogleFonts.playfairDisplay(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
          height: 1.2,
        ),
        headlineLarge: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        headlineMedium: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        titleLarge: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
        bodyLarge: GoogleFonts.inter(
          color: AppColors.textPrimary,
          height: 1.6,
        ),
        bodyMedium: GoogleFonts.inter(
          color: AppColors.textSecondary,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bgPrimary.withValues(alpha: 0.8),
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: AppColors.textPrimary,
        ),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.bgSecondary,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.bgCard,
        elevation: 12,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgInput,
        hoverColor: AppColors.bgSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.accentPrimary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        hintStyle: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accentPrimary,
          foregroundColor: AppColors.bgPrimary,
          elevation: 4,
          shadowColor: AppColors.accentPrimary.withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.borderColor, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.2,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.bgTertiary,
        selectedColor: AppColors.accentPrimary.withValues(alpha: 0.2),
        labelStyle: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500),
        side: const BorderSide(color: AppColors.borderColor),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderColor,
        thickness: 1,
        space: 24,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.bgTertiary,
        contentTextStyle: GoogleFonts.inter(color: AppColors.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.borderColor),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 12,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.bgSecondary,
        elevation: 24,
        shadowColor: Colors.black.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderColor),
        ),
        titleTextStyle: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        contentTextStyle: GoogleFonts.inter(
          color: AppColors.textSecondary,
          fontSize: 15,
          height: 1.5,
        ),
      ),
    );
  }
}
