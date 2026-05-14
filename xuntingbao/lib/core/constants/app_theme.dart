import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);

  static const Color secondary = Color(0xFF10B981);
  static const Color secondaryLight = Color(0xFF34D399);

  static const Color background = Color(0xFF0F172A);
  static const Color surface = Color(0xFF1E293B);
  static const Color surfaceLight = Color(0xFF334155);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textHint = Color(0xFF64748B);

  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);

  static const Color divider = Color(0xFF334155);
}

class AppSizes {
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 48.0;

  static const double radiusS = 4.0;
  static const double radiusM = 8.0;
  static const double radiusL = 12.0;
  static const double radiusXL = 16.0;

  static const double iconS = 16.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;

  static const double fontSizeCaption = 12.0;
  static const double fontSizeBody = 14.0;
  static const double fontSizeSubtitle = 16.0;
  static const double fontSizeTitle = 20.0;
  static const double fontSizeHeadline = 24.0;
  static const double fontSizeDisplay = 32.0;

  static const double tvCardWidth = 280.0;
  static const double tvCardHeight = 200.0;
  static const double phoneCardWidth = 160.0;
  static const double phoneCardHeight = 120.0;
}

class AppTextStyles {
  static TextStyle get displayLarge => GoogleFonts.notoSansSc(
        fontSize: AppSizes.fontSizeDisplay,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      );

  static TextStyle get headline => GoogleFonts.notoSansSc(
        fontSize: AppSizes.fontSizeHeadline,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      );

  static TextStyle get title => GoogleFonts.notoSansSc(
        fontSize: AppSizes.fontSizeTitle,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get subtitle => GoogleFonts.notoSansSc(
        fontSize: AppSizes.fontSizeSubtitle,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      );

  static TextStyle get body => GoogleFonts.notoSansSc(
        fontSize: AppSizes.fontSizeBody,
        color: AppColors.textSecondary,
      );

  static TextStyle get caption => GoogleFonts.notoSansSc(
        fontSize: AppSizes.fontSizeCaption,
        color: AppColors.textHint,
      );

  static TextStyle get button => GoogleFonts.notoSansSc(
        fontSize: AppSizes.fontSizeBody,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );
}

class AppDurations {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration pageTransition = Duration(milliseconds: 400);
}

class AppAnimations {
  static const Curve defaultCurve = Curves.easeInOut;
  static const Curve bounce = Curves.elasticOut;
  static const Curve smooth = Curves.easeOutCubic;
}
