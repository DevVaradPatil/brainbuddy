import 'package:flutter/services.dart';
import '../../models/app_usage.dart';
import '../../models/daily_usage.dart';
import '../../../core/constants/tracked_apps.dart';
import '../../../core/utils/time_formatter.dart';

/// Native module for accessing Android Usage Stats
class UsageStatsModule {
  static const MethodChannel _channel = MethodChannel(
    'com.varaddev.brainbuddy/usage',
  );

  static UsageStatsModule? _instance;

  UsageStatsModule._();

  static UsageStatsModule get instance {
    _instance ??= UsageStatsModule._();
    return _instance!;
  }

  /// Check if usage stats permission is granted
  Future<bool> hasUsageStatsPermission() async {
    try {
      final bool result = await _channel.invokeMethod(
        'hasUsageStatsPermission',
      );
      return result;
    } catch (e) {
      print('Error checking permission: $e');
      return false;
    }
  }

  /// Request usage stats permission (opens settings)
  Future<bool> requestUsageStatsPermission() async {
    try {
      await _channel.invokeMethod('requestUsageStatsPermission');
      return true;
    } catch (e) {
      print('Error requesting permission: $e');
      return false;
    }
  }

  /// Get today's total usage
  Future<Map<String, dynamic>> getTodayUsage() async {
    try {
      final Map<dynamic, dynamic> result = await _channel.invokeMethod(
        'getTodayUsage',
      );
      return {
        'totalTime': result['totalTime'] ?? 0,
        'totalTimeFormatted': result['totalTimeFormatted'] ?? '0m',
        'apps': (result['apps'] as List?)?.cast<String>() ?? [],
        'appsCount': result['appsCount'] ?? 0,
      };
    } catch (e) {
      print('Error getting today usage: $e');
      // Return empty data
      return {
        'totalTime': 0,
        'totalTimeFormatted': '0m',
        'apps': <String>[],
        'appsCount': 0,
      };
    }
  }

  /// Get detailed per-app usage for today
  Future<List<AppUsage>> getAppUsageDetails() async {
    try {
      final List<dynamic> result = await _channel.invokeMethod(
        'getAppUsageDetails',
      );
      return result.map((app) {
        final map = Map<String, dynamic>.from(app);
        // Override display name with our mapped names
        final packageName = map['packageName'] ?? '';
        map['name'] = TrackedApps.getDisplayName(packageName);
        return AppUsage.fromJson(map);
      }).toList();
    } catch (e) {
      print('Error getting app details: $e');
      return [];
    }
  }

  /// Get weekly usage (last 7 days)
  Future<List<DailyUsage>> getWeeklyUsage() async {
    try {
      final List<dynamic> result = await _channel.invokeMethod(
        'getWeeklyUsage',
      );
      return result.map((day) {
        final map = Map<String, dynamic>.from(day);
        // Convert topApps to proper format
        if (map['topApps'] != null) {
          map['topApps'] = (map['topApps'] as List).map((app) {
            final appMap = Map<String, dynamic>.from(app);
            final packageName = appMap['packageName'] ?? '';
            appMap['name'] = TrackedApps.getDisplayName(packageName);
            appMap['timeFormatted'] = TimeFormatter.formatMinutes(
              appMap['time'] ?? 0,
            );
            return appMap;
          }).toList();
        }
        map['totalTimeFormatted'] = TimeFormatter.formatMinutes(
          map['totalTime'] ?? 0,
        );
        return DailyUsage.fromJson(map);
      }).toList();
    } catch (e) {
      print('Error getting weekly usage: $e');
      return [];
    }
  }

  /// Get today's usage as DailyUsage object
  Future<DailyUsage> getTodayUsageDetails() async {
    final usage = await getTodayUsage();
    final apps = await getAppUsageDetails();

    return DailyUsage(
      date: DateTime.now(),
      totalMinutes: usage['totalTime'],
      totalTimeFormatted: usage['totalTimeFormatted'],
      topApps: apps.take(10).toList(),
      appsCount: usage['appsCount'],
    );
  }

  /// Get yesterday's total usage in minutes
  Future<int> getYesterdayUsage() async {
    try {
      final int result = await _channel.invokeMethod('getYesterdayUsage');
      return result;
    } catch (e) {
      print('Error getting yesterday usage: $e');
      return 0;
    }
  }
}
