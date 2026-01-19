import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import '../data/datasources/native/usage_stats_module.dart';

/// Service for managing app permissions
class PermissionService {
  static PermissionService? _instance;

  PermissionService._();

  static PermissionService get instance {
    _instance ??= PermissionService._();
    return _instance!;
  }

  /// Check if usage stats permission is granted (Android only)
  Future<bool> hasUsageStatsPermission() async {
    if (!Platform.isAndroid) return false;
    return await UsageStatsModule.instance.hasUsageStatsPermission();
  }

  /// Request usage stats permission (opens settings)
  Future<void> requestUsageStatsPermission() async {
    if (!Platform.isAndroid) return;
    await UsageStatsModule.instance.requestUsageStatsPermission();
  }

  /// Check if notification permission is granted
  Future<bool> hasNotificationPermission() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  /// Request notification permission
  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  /// Check all required permissions
  Future<Map<String, bool>> checkAllPermissions() async {
    return {
      'usageStats': await hasUsageStatsPermission(),
      'notifications': await hasNotificationPermission(),
    };
  }

  /// Check if platform supports usage tracking
  bool get supportsUsageTracking => Platform.isAndroid;
}
