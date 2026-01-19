import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/time_formatter.dart';
import '../../models/streak_record.dart';
import '../../models/user_settings.dart';

/// Local storage service using SharedPreferences
class StorageService {
  static StorageService? _instance;
  SharedPreferences? _prefs;

  StorageService._();

  static StorageService get instance {
    _instance ??= StorageService._();
    return _instance!;
  }

  /// Initialize storage
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('StorageService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // ============== User Data ==============

  /// Get username
  Future<String?> getUserName() async {
    return prefs.getString('userName');
  }

  /// Set username
  Future<void> setUserName(String name) async {
    await prefs.setString('userName', name.trim());
  }

  /// Check if permissions were requested
  Future<bool> getPermissionsRequested() async {
    return prefs.getBool('permissionsRequested') ?? false;
  }

  /// Set permissions requested flag
  Future<void> setPermissionsRequested(bool value) async {
    await prefs.setBool('permissionsRequested', value);
  }

  // ============== Settings ==============

  /// Get daily limit in minutes
  Future<int> getDailyLimit() async {
    return prefs.getInt('dailyLimit') ?? AppConstants.defaultDailyLimitMinutes;
  }

  /// Set daily limit in minutes
  Future<void> setDailyLimit(int minutes) async {
    await prefs.setInt('dailyLimit', minutes);
  }

  /// Get notifications enabled
  Future<bool> getNotificationsEnabled() async {
    return prefs.getBool('notificationsEnabled') ?? true;
  }

  /// Set notifications enabled
  Future<void> setNotificationsEnabled(bool value) async {
    await prefs.setBool('notificationsEnabled', value);
  }

  /// Get all user settings
  Future<UserSettings> getUserSettings() async {
    return UserSettings(
      userName: await getUserName(),
      dailyLimitMinutes: await getDailyLimit(),
      notificationsEnabled: await getNotificationsEnabled(),
      permissionsRequested: await getPermissionsRequested(),
    );
  }

  // ============== Streaks ==============

  /// Get current streak
  Future<int> getCurrentStreak() async {
    return prefs.getInt('userStreak') ?? 0;
  }

  /// Set current streak
  Future<void> setCurrentStreak(int streak) async {
    await prefs.setInt('userStreak', streak);
  }

  /// Get best streak
  Future<int> getBestStreak() async {
    return prefs.getInt('bestStreak') ?? 0;
  }

  /// Set best streak
  Future<void> setBestStreak(int streak) async {
    await prefs.setInt('bestStreak', streak);
  }

  /// Get last streak check date
  Future<String?> getLastStreakCheck() async {
    return prefs.getString('lastStreakCheck');
  }

  /// Set last streak check date
  Future<void> setLastStreakCheck(String date) async {
    await prefs.setString('lastStreakCheck', date);
  }

  /// Get streak history
  Future<List<StreakRecord>> getStreakHistory() async {
    final historyJson = prefs.getString('streakHistory');
    if (historyJson == null) return [];

    try {
      final List<dynamic> decoded = jsonDecode(historyJson);
      return decoded
          .map((e) => StreakRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Save streak to history
  Future<void> saveStreakToHistory(StreakRecord record) async {
    final history = await getStreakHistory();
    history.add(record);

    // Keep last 50 streaks
    final trimmedHistory = history.length > AppConstants.maxStreakHistoryEntries
        ? history.sublist(history.length - AppConstants.maxStreakHistoryEntries)
        : history;

    await prefs.setString(
      'streakHistory',
      jsonEncode(trimmedHistory.map((e) => e.toJson()).toList()),
    );
  }

  /// Get streak statistics
  Future<StreakStats> getStreakStats() async {
    final history = await getStreakHistory();
    final current = await getCurrentStreak();
    final best = await getBestStreak();

    final totalStreaks = history.length;
    final totalDays = history.fold<int>(
      0,
      (sum, record) => sum + record.length,
    );
    final avgLength = totalStreaks > 0 ? totalDays / totalStreaks : 0.0;

    return StreakStats(
      currentStreak: current,
      bestStreak: best,
      totalStreaks: totalStreaks,
      totalDays: totalDays,
      averageStreakLength: avgLength,
      history: history,
    );
  }

  /// Reset streak
  Future<void> resetStreak() async {
    final currentStreak = await getCurrentStreak();
    if (currentStreak > 0) {
      final lastCheck = await getLastStreakCheck();
      final today = TimeFormatter.toDateString(DateTime.now());
      await saveStreakToHistory(
        StreakRecord(
          length: currentStreak,
          startDate: lastCheck ?? today,
          endDate: today,
          timestamp: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    }
    await setCurrentStreak(0);
    await prefs.setString(
      'lastBrokenDate',
      TimeFormatter.toDateString(DateTime.now()),
    );
  }

  // ============== Notifications ==============

  /// Get last notification time
  Future<int?> getLastNotificationTime() async {
    return prefs.getInt('last_notification_time');
  }

  /// Set last notification time
  Future<void> setLastNotificationTime(int timestamp) async {
    await prefs.setInt('last_notification_time', timestamp);
  }

  /// Get last processed usage (for deduplication)
  Future<int> getLastProcessedUsage() async {
    return prefs.getInt('last_processed_usage') ?? 0;
  }

  /// Set last processed usage
  Future<void> setLastProcessedUsage(int usage) async {
    await prefs.setInt('last_processed_usage', usage);
  }

  /// Get last notified milestone percentage
  Future<int?> getLastNotifiedMilestone() async {
    final today = TimeFormatter.toDateString(DateTime.now());
    final savedDate = prefs.getString('last_milestone_date');
    if (savedDate != today) {
      // Reset milestone tracking for new day
      return null;
    }
    return prefs.getInt('last_notified_milestone');
  }

  /// Set last notified milestone percentage
  Future<void> setLastNotifiedMilestone(int milestone) async {
    final today = TimeFormatter.toDateString(DateTime.now());
    await prefs.setString('last_milestone_date', today);
    await prefs.setInt('last_notified_milestone', milestone);
  }

  /// Get last encouragement notification date
  Future<String?> getLastEncouragementDate() async {
    return prefs.getString('last_encouragement_date');
  }

  /// Set last encouragement notification date
  Future<void> setLastEncouragementDate(String date) async {
    await prefs.setString('last_encouragement_date', date);
  }

  // ============== Usage History ==============

  /// Store usage snapshot
  Future<void> storeUsageSnapshot(Map<String, dynamic> usage) async {
    final today = TimeFormatter.toDateString(DateTime.now());
    final key = 'usage_history_$today';

    List<dynamic> history = [];
    final historyJson = prefs.getString(key);
    if (historyJson != null) {
      history = jsonDecode(historyJson);
    }

    history.add({
      ...usage,
      'timestamp': DateTime.now().toIso8601String(),
      'source': 'background_task',
    });

    // Keep last 96 entries (every 15 minutes for 24 hours)
    if (history.length > AppConstants.maxUsageSnapshotsPerDay) {
      history = history.sublist(
        history.length - AppConstants.maxUsageSnapshotsPerDay,
      );
    }

    await prefs.setString(key, jsonEncode(history));

    // Cleanup old history
    await _cleanupOldHistory();
  }

  /// Cleanup old usage history
  Future<void> _cleanupOldHistory() async {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    final keys =
        prefs.getKeys().where((k) => k.startsWith('usage_history_')).toList();

    for (final key in keys) {
      final dateString = key.replaceFirst('usage_history_', '');
      try {
        final date = TimeFormatter.fromDateString(dateString);
        if (date.isBefore(sevenDaysAgo)) {
          await prefs.remove(key);
        }
      } catch (e) {
        // Invalid date format, remove the key
        await prefs.remove(key);
      }
    }
  }

  // ============== Reset ==============

  /// Reset all settings to defaults
  Future<void> resetToDefaults() async {
    await setDailyLimit(AppConstants.defaultDailyLimitMinutes);
    await setNotificationsEnabled(true);
  }

  /// Clear all data
  Future<void> clearAll() async {
    await prefs.clear();
  }
}
