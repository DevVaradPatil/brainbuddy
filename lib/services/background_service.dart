import 'package:workmanager/workmanager.dart';
import '../data/datasources/local/storage_service.dart';
import '../data/datasources/native/usage_stats_module.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/time_formatter.dart';
import 'notification_service.dart';
import 'streak_service.dart';

/// Background service for periodic usage checks
class BackgroundService {
  static const String taskName = 'brainbuddy_usage_check';
  static const String morningTaskName = 'brainbuddy_morning_motivation';

  /// Initialize background service
  static Future<void> init() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  }

  /// Register periodic task for usage monitoring
  static Future<void> registerPeriodicTask() async {
    // Cancel any existing tasks first
    await Workmanager().cancelAll();

    // Register main usage check task (every 15 minutes)
    await Workmanager().registerPeriodicTask(
      taskName,
      taskName,
      frequency: AppConstants.backgroundCheckInterval,
      constraints: Constraints(
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresDeviceIdle: false,
        requiresStorageNotLow: false,
      ),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
      backoffPolicy: BackoffPolicy.linear,
      backoffPolicyDelay: const Duration(minutes: 5),
    );
  }

  /// Cancel all background tasks
  static Future<void> cancelAll() async {
    await Workmanager().cancelAll();
  }
}

/// Background task callback (must be top-level function)
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // Initialize storage
      await StorageService.instance.init();

      // Check if usage stats permission is granted
      final usageModule = UsageStatsModule.instance;
      final hasPermission = await usageModule.hasUsageStatsPermission();
      if (!hasPermission) {
        print('Background task: No usage stats permission');
        return Future.value(true);
      }

      // Initialize notifications
      await NotificationService.instance.init();

      // Get current usage and daily limit
      final usage = await usageModule.getTodayUsage();
      final storage = StorageService.instance;
      final dailyLimit = await storage.getDailyLimit();
      final usageMinutes = usage['totalTime'] as int;
      final percentage = (usageMinutes / dailyLimit) * 100;

      // Store usage snapshot for history
      await storage.storeUsageSnapshot(usage);

      // Get last notified milestone to avoid duplicate notifications
      final lastNotifiedMilestone = await storage.getLastNotifiedMilestone();
      final lastProcessedUsage = await storage.getLastProcessedUsage();
      final lastPercentage = (lastProcessedUsage / dailyLimit) * 100;

      // Check which milestone we've crossed
      int? currentMilestone;
      for (final milestone in AppConstants.usageMilestones) {
        if (percentage >= milestone) {
          currentMilestone = milestone;
        }
      }

      // Send notification if we crossed a new milestone
      bool shouldNotify = false;
      if (currentMilestone != null &&
          currentMilestone > (lastNotifiedMilestone ?? 0)) {
        // We crossed a new milestone
        shouldNotify = true;
        await storage.setLastNotifiedMilestone(currentMilestone);
      }

      // Also notify if usage jumped significantly (more than 20 percentage points)
      if (!shouldNotify &&
          percentage > 50 &&
          (percentage - lastPercentage) >= 20) {
        shouldNotify = true;
      }

      // Send notification if needed
      if (shouldNotify) {
        await NotificationService.instance.sendBrainHealthNotification(
          usageMinutes,
          dailyLimit,
        );
      }

      // Check for encouraging notification in the morning (between 8-10 AM)
      final now = DateTime.now();
      if (now.hour >= 8 && now.hour <= 10) {
        final lastEncouragement = await storage.getLastEncouragementDate();
        final today = TimeFormatter.toDateString(now);
        if (lastEncouragement != today &&
            percentage <= AppConstants.lowUsageThreshold) {
          final currentStreak = await StreakService.instance.getCurrentStreak();
          await NotificationService.instance
              .sendEncouragingNotification(currentStreak);
          await storage.setLastEncouragementDate(today);
        }
      }

      // Update last processed usage
      await storage.setLastProcessedUsage(usageMinutes);

      // Reset milestone tracking at midnight
      if (now.hour == 0 && now.minute < 20) {
        await storage.setLastNotifiedMilestone(0);
      }

      print(
          'Background task completed: $usageMinutes min, ${percentage.toStringAsFixed(1)}%, milestone: $currentMilestone');
      return Future.value(true);
    } catch (e) {
      print('Background task error: $e');
      return Future.value(false);
    }
  });
}
