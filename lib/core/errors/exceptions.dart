/// Custom exception for usage stats operations
class UsageStatsException implements Exception {
  final String message;
  final String? code;

  UsageStatsException(this.message, {this.code});

  @override
  String toString() => 'UsageStatsException: $message';
}

/// Custom exception for permission errors
class PermissionException implements Exception {
  final String message;
  final String? permissionType;

  PermissionException(this.message, {this.permissionType});

  @override
  String toString() => 'PermissionException: $message';
}

/// Custom exception for storage errors
class StorageException implements Exception {
  final String message;
  final String? key;

  StorageException(this.message, {this.key});

  @override
  String toString() => 'StorageException: $message';
}

/// Custom exception for notification errors
class NotificationException implements Exception {
  final String message;

  NotificationException(this.message);

  @override
  String toString() => 'NotificationException: $message';
}
