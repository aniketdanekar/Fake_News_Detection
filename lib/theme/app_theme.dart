import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Modern glassmorphic theme tailored for Fake News Detection over a
/// newspaper & digital-news collage backdrop.
class AppTheme {
  // Vibrant royal-indigo & crimson palette matching the original app
  static const Color deepIndigo = Color(0xFF1D2671);
  static const Color crimsonRose = Color(0xFFC33764);
  static const Color inkDark = Color(0xFF0E1328);
  static const Color glassFill = Color(0xB8111833);
  static const Color glassFillLight = Color(0x881A2347);
  static const Color glassBorder = Color(0x3DFFFFFF);

  // Typography colors
  static const Color newsprint = Color(0xFFFFFFFF);
  static const Color mutedInk = Color(0xFFD6DCEB);

  // Accent & verdict colors
  static const Color accentCoral = Color(0xFFFF6B8B);
  static const Color accentGold = Color(0xFFFFD166);
  static const Color fakeCrimson = Color(0xFFFF4D6D);
  static const Color realEmerald = Color(0xFF10B981);
  static const Color pressAmber = Color(0xFFF59E0B);
  static const Color wireBlue = Color(0xFF38BDF8);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [deepIndigo, crimsonRose],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static TextStyle mastheadStyle({
    double fontSize = 26,
    Color color = newsprint,
  }) =>
      GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle bodyStyle({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w400,
    Color color = newsprint,
    double? height,
  }) =>
      GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
      );

  static TextStyle monoLabelStyle({
    double fontSize = 11,
    FontWeight fontWeight = FontWeight.w600,
    Color color = accentGold,
    double letterSpacing = 0.8,
  }) =>
      GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
      );

  static ThemeData buildTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: inkDark,
      colorScheme: const ColorScheme.dark(
        primary: accentCoral,
        secondary: wireBlue,
        surface: glassFill,
        error: fakeCrimson,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: newsprint),
        titleTextStyle: mastheadStyle(fontSize: 20),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: inkDark,
        contentTextStyle: bodyStyle(fontSize: 14, color: newsprint),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: glassBorder),
        ),
      ),
    );
  }
}

/// Frosted glass container that lets the newspaper/online-news background show through.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? borderColor;
  final Color? fillColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 18,
    this.borderColor,
    this.fillColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: fillColor ?? AppTheme.glassFill,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor ?? AppTheme.glassBorder,
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Visual styling derived from a prediction verdict.
class VerdictStyle {
  final String stamp;
  final String headline;
  final String defaultSummary;
  final Color color;
  final IconData icon;

  const VerdictStyle({
    required this.stamp,
    required this.headline,
    required this.defaultSummary,
    required this.color,
    required this.icon,
  });

  static VerdictStyle fromPrediction(String prediction) {
    if (prediction == 'Fake News') {
      return const VerdictStyle(
        stamp: 'FAKE NEWS DETECTED',
        headline: 'Fake News Detected!',
        defaultSummary:
            'This news article conflicts with credible reporting or shows signs of misinformation.',
        color: AppTheme.fakeCrimson,
        icon: Icons.warning_rounded,
      );
    }
    if (prediction == 'Unverified') {
      return const VerdictStyle(
        stamp: 'UNVERIFIED CLAIM',
        headline: 'Unverified Claim',
        defaultSummary:
            'Could not find enough live reporting to confirm or debunk this claim.',
        color: AppTheme.pressAmber,
        icon: Icons.help_outline_rounded,
      );
    }
    return const VerdictStyle(
      stamp: 'VERIFIED REAL NEWS',
      headline: 'Real News!',
      defaultSummary:
          'This news article aligns with credible real-world reporting. Stay informed!',
      color: AppTheme.realEmerald,
      icon: Icons.verified_rounded,
    );
  }
}
