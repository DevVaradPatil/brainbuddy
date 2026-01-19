import 'package:flutter/material.dart';

/// Application color palette
class AppColors {
  // Primary
  static const Color primaryIndigo = Color(0xFF6366F1);
  static const Color primaryIndigoDark = Color(0xFF4F46E5);

  // Success
  static const Color successGreen = Color(0xFF10B981);
  static const Color successGreenDark = Color(0xFF059669);

  // Warning
  static const Color warningYellow = Color(0xFFF59E0B);
  static const Color warningOrange = Color(0xFFD97706);

  // Danger
  static const Color dangerRed = Color(0xFFEF4444);
  static const Color dangerRedDark = Color(0xFFDC2626);

  // Accent
  static const Color accentPurple = Color(0xFF8B5CF6);

  // Neutrals
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray400 = Color(0xFF9CA3AF);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray700 = Color(0xFF374151);
  static const Color gray800 = Color(0xFF1F2937);
  static const Color gray900 = Color(0xFF111827);

  // Usage health colors
  static const Color healthGreen = Color(0xFF10B981);
  static const Color healthYellow = Color(0xFFFBBF24);
  static const Color healthOrange = Color(0xFFF59E0B);
  static const Color healthRed = Color(0xFFEF4444);

  // Brain health state colors
  static const Color brainHealthy = Color(0xFF10B981);
  static const Color brainTired = Color(0xFFFBBF24);
  static const Color brainStrained = Color(0xFFF59E0B);
  static const Color brainDamaged = Color(0xFFEF4444);
  static const Color brainCritical = Color(0xFFDC2626);

  // App brand colors
  static const Color instagramPink = Color(0xFFE1306C);
  static const Color youtubeRed = Color(0xFFFF0000);
  static const Color tiktokBlack = Color(0xFF000000);
  static const Color snapchatYellow = Color(0xFFFFFC00);
  static const Color facebookBlue = Color(0xFF1877F2);
  static const Color twitterBlue = Color(0xFF1DA1F2);
  static const Color redditOrange = Color(0xFFFF4500);
  static const Color netflixRed = Color(0xFFE50914);
  static const Color spotifyGreen = Color(0xFF1DB954);
  static const Color messengerBlue = Color(0xFF0084FF);
  static const Color pinterestRed = Color(0xFFE60023);

  /// Get color based on usage percentage
  static Color getUsageColor(double percentage) {
    if (percentage <= 50) return healthGreen;
    if (percentage <= 75) return healthYellow;
    if (percentage <= 90) return healthOrange;
    return healthRed;
  }

  /// Get brain health color based on percentage
  static Color getBrainHealthColor(double healthPercentage) {
    if (healthPercentage >= 75) return brainHealthy;
    if (healthPercentage >= 50) return brainTired;
    if (healthPercentage >= 25) return brainStrained;
    if (healthPercentage >= 0) return brainDamaged;
    return brainCritical;
  }
}
