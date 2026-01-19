/// Application-wide constants
class AppConstants {
  // App info
  static const String appName = 'BrainBuddy';
  static const String appVersion = '1.0.0';
  static const String packageName = 'com.varaddev.brainbuddy';

  // Default values
  static const int defaultDailyLimitMinutes = 120; // 2 hours
  static const int maxDailyLimitHours = 12;
  static const int minuteStep = 5;

  // Background task
  static const String backgroundTaskName = 'brainbuddy_usage_check';
  static const Duration backgroundCheckInterval = Duration(minutes: 15);

  // Notification cooldown (minimum time between notifications)
  static const Duration notificationCooldown = Duration(minutes: 10);

  // Storage limits
  static const int maxStreakHistoryEntries = 50;
  static const int maxUsageSnapshotsPerDay = 96; // Every 15 minutes

  // Animation
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration fastAnimationDuration = Duration(milliseconds: 150);

  // Streak milestones for notifications
  static const List<int> streakMilestones = [7, 14, 21, 30, 60, 90, 180, 365];

  // Usage milestones for notifications (percentage)
  static const List<int> usageMilestones = [25, 50, 75, 90, 100, 125, 150];

  // Time-based check intervals (for more responsive tracking)
  static const Duration activeCheckInterval = Duration(minutes: 5);

  // Low usage reward threshold (percentage) - send encouraging message below this
  static const int lowUsageThreshold = 30;
}
