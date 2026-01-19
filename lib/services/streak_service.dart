import 'dart:io';
import '../data/datasources/local/storage_service.dart';
import '../data/datasources/native/usage_stats_module.dart';
import '../data/models/streak_record.dart';
import '../core/utils/time_formatter.dart';
import 'notification_service.dart';

/// Service for managing user streaks
class StreakService {
  static StreakService? _instance;

  StreakService._();

  static StreakService get instance {
    _instance ??= StreakService._();
    return _instance!;
  }

  StorageService get _storage => StorageService.instance;

  /// Check and update streak based on yesterday's usage
  /// This should be called once per day when app opens
  Future<int> checkAndUpdateStreak() async {
    final today = TimeFormatter.toDateString(DateTime.now());
    final lastCheck = await _storage.getLastStreakCheck();

    // Already checked today
    if (lastCheck == today) {
      return await _storage.getCurrentStreak();
    }

    final dailyLimit = await _storage.getDailyLimit();
    final currentStreak = await _storage.getCurrentStreak();
    int newStreak = currentStreak;

    // Get yesterday's usage
    int yesterdayUsage = 0;
    if (Platform.isAndroid) {
      yesterdayUsage = await UsageStatsModule.instance.getYesterdayUsage();
    }

    // Determine if this is the first time opening the app or a new day
    if (lastCheck == null) {
      // First time using the app - start at 0, will build from here
      newStreak = 0;
    } else {
      final lastCheckDate = TimeFormatter.fromDateString(lastCheck);
      final daysDifference = DateTime.now().difference(lastCheckDate).inDays;

      if (daysDifference == 1) {
        // Normal case: checked yesterday
        if (yesterdayUsage <= dailyLimit) {
          // Yesterday was under limit - increase streak
          newStreak = currentStreak + 1;
        } else {
          // Yesterday exceeded limit - reset streak
          if (currentStreak > 0) {
            await _saveStreakToHistory(currentStreak, lastCheck, today);
          }
          newStreak = 0;
        }
      } else if (daysDifference > 1) {
        // Missed days (app wasn't opened) - reset streak
        if (currentStreak > 0) {
          await _saveStreakToHistory(currentStreak, lastCheck, today);
        }
        newStreak = 0;
      }
      // If daysDifference == 0, we already returned above
    }

    await _storage.setCurrentStreak(newStreak);
    await _storage.setLastStreakCheck(today);

    // Update best streak if needed
    final bestStreak = await _storage.getBestStreak();
    if (newStreak > bestStreak) {
      await _storage.setBestStreak(newStreak);
      if (newStreak >= 7) {
        await _sendStreakMilestoneNotification(newStreak, isNewBest: true);
      }
    }

    // Check for streak milestones
    await _checkStreakMilestones(newStreak, bestStreak);

    return newStreak;
  }

  /// Legacy method - now delegates to checkAndUpdateStreak
  Future<int> updateStreak(int todayUsage, int dailyLimit) async {
    return await checkAndUpdateStreak();
  }

  /// Save streak to history
  Future<void> _saveStreakToHistory(
    int length,
    String start,
    String end,
  ) async {
    if (length <= 0) return;

    final record = StreakRecord(
      length: length,
      startDate: start,
      endDate: end,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    await _storage.saveStreakToHistory(record);
  }

  /// Check for streak milestones and send notifications
  Future<void> _checkStreakMilestones(int streak, int bestStreak) async {
    if (streak <= 0) return;

    // Check weekly milestones
    if (streak >= 14 && streak % 7 == 0) {
      await _sendStreakMilestoneNotification(streak);
    }
  }

  /// Send streak milestone notification
  Future<void> _sendStreakMilestoneNotification(
    int streak, {
    bool isNewBest = false,
  }) async {
    final notificationService = NotificationService.instance;

    if (isNewBest) {
      await notificationService.sendStreakNotification(
        title: '🏆 New Best Streak!',
        body: 'Amazing! You\'ve reached a $streak-day streak - your best ever!',
      );
    } else {
      await notificationService.sendStreakNotification(
        title: 'Streak Milestone!',
        body: '$streak days strong! Keep up the great work!',
      );
    }
  }

  /// Get current streak
  Future<int> getCurrentStreak() async {
    return await _storage.getCurrentStreak();
  }

  /// Get best streak
  Future<int> getBestStreak() async {
    return await _storage.getBestStreak();
  }

  /// Get streak statistics
  Future<StreakStats> getStreakStats() async {
    return await _storage.getStreakStats();
  }

  /// Reset streak
  Future<void> resetStreak() async {
    await _storage.resetStreak();
  }
}
