import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'colors.dart';

/// Tracked social media apps configuration
class TrackedApp {
  final String packageName;
  final String displayName;
  final IconData icon;
  final Color color;

  const TrackedApp({
    required this.packageName,
    required this.displayName,
    required this.icon,
    required this.color,
  });
}

class TrackedApps {
  static const List<String> packageNames = [
    'com.instagram.android',
    'com.google.android.youtube',
    'com.zhiliaoapp.musically', // TikTok
    'com.snapchat.android',
    'com.facebook.katana',
    'com.twitter.android',
    'com.reddit.frontpage',
    'com.netflix.mediaclient',
    'com.spotify.music',
    'com.facebook.orca',
    'com.pinterest',
  ];

  static final Map<String, TrackedApp> apps = {
    'com.instagram.android': TrackedApp(
      packageName: 'com.instagram.android',
      displayName: 'Instagram',
      icon: LucideIcons.instagram,
      color: AppColors.instagramPink,
    ),
    'com.google.android.youtube': TrackedApp(
      packageName: 'com.google.android.youtube',
      displayName: 'YouTube',
      icon: LucideIcons.youtube,
      color: AppColors.youtubeRed,
    ),
    'com.zhiliaoapp.musically': TrackedApp(
      packageName: 'com.zhiliaoapp.musically',
      displayName: 'TikTok',
      icon: LucideIcons.music,
      color: AppColors.tiktokBlack,
    ),
    'com.snapchat.android': TrackedApp(
      packageName: 'com.snapchat.android',
      displayName: 'Snapchat',
      icon: LucideIcons.ghost,
      color: AppColors.snapchatYellow,
    ),
    'com.facebook.katana': TrackedApp(
      packageName: 'com.facebook.katana',
      displayName: 'Facebook',
      icon: LucideIcons.facebook,
      color: AppColors.facebookBlue,
    ),
    'com.twitter.android': TrackedApp(
      packageName: 'com.twitter.android',
      displayName: 'Twitter/X',
      icon: LucideIcons.twitter,
      color: AppColors.twitterBlue,
    ),
    'com.reddit.frontpage': TrackedApp(
      packageName: 'com.reddit.frontpage',
      displayName: 'Reddit',
      icon: LucideIcons.messageCircle,
      color: AppColors.redditOrange,
    ),
    'com.netflix.mediaclient': TrackedApp(
      packageName: 'com.netflix.mediaclient',
      displayName: 'Netflix',
      icon: LucideIcons.tv,
      color: AppColors.netflixRed,
    ),
    'com.spotify.music': TrackedApp(
      packageName: 'com.spotify.music',
      displayName: 'Spotify',
      icon: LucideIcons.headphones,
      color: AppColors.spotifyGreen,
    ),
    'com.facebook.orca': TrackedApp(
      packageName: 'com.facebook.orca',
      displayName: 'Messenger',
      icon: LucideIcons.messageSquare,
      color: AppColors.messengerBlue,
    ),
    'com.pinterest': TrackedApp(
      packageName: 'com.pinterest',
      displayName: 'Pinterest',
      icon: LucideIcons.image,
      color: AppColors.pinterestRed,
    ),
  };

  /// Get app info from package name
  static TrackedApp? getApp(String packageName) => apps[packageName];

  /// Get display name from package name
  static String getDisplayName(String packageName) {
    return apps[packageName]?.displayName ?? packageName.split('.').last;
  }

  /// Get icon from package name
  static IconData getIcon(String packageName) {
    return apps[packageName]?.icon ?? Icons.apps;
  }

  /// Get color from package name
  static Color getColor(String packageName) {
    return apps[packageName]?.color ?? AppColors.gray500;
  }
}
