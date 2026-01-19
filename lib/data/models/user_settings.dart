/// Model for user settings
class UserSettings {
  final String? userName;
  final int dailyLimitMinutes;
  final bool notificationsEnabled;
  final bool permissionsRequested;

  UserSettings({
    this.userName,
    this.dailyLimitMinutes = 120,
    this.notificationsEnabled = true,
    this.permissionsRequested = false,
  });

  UserSettings copyWith({
    String? userName,
    int? dailyLimitMinutes,
    bool? notificationsEnabled,
    bool? permissionsRequested,
  }) {
    return UserSettings(
      userName: userName ?? this.userName,
      dailyLimitMinutes: dailyLimitMinutes ?? this.dailyLimitMinutes,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      permissionsRequested: permissionsRequested ?? this.permissionsRequested,
    );
  }

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      userName: json['userName'],
      dailyLimitMinutes: json['dailyLimitMinutes'] ?? 120,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      permissionsRequested: json['permissionsRequested'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'dailyLimitMinutes': dailyLimitMinutes,
      'notificationsEnabled': notificationsEnabled,
      'permissionsRequested': permissionsRequested,
    };
  }

  /// Get daily limit in hours
  int get dailyLimitHours => dailyLimitMinutes ~/ 60;

  /// Get remaining minutes after hours
  int get dailyLimitRemainingMinutes => dailyLimitMinutes % 60;

  /// Get formatted daily limit string
  String get dailyLimitFormatted {
    final hours = dailyLimitHours;
    final minutes = dailyLimitRemainingMinutes;
    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}m';
    }
  }

  @override
  String toString() {
    return 'UserSettings(userName: $userName, dailyLimit: $dailyLimitMinutes, notifications: $notificationsEnabled)';
  }
}
