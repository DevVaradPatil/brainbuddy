import 'app_usage.dart';

/// Model for daily usage data
class DailyUsage {
  final DateTime date;
  final int totalMinutes;
  final String totalTimeFormatted;
  final List<AppUsage> topApps;
  final int appsCount;

  DailyUsage({
    required this.date,
    required this.totalMinutes,
    required this.totalTimeFormatted,
    required this.topApps,
    required this.appsCount,
  });

  factory DailyUsage.fromJson(Map<String, dynamic> json) {
    final apps =
        (json['topApps'] as List<dynamic>?)
            ?.map((e) => AppUsage.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return DailyUsage(
      date: DateTime.parse(json['date'] as String),
      totalMinutes: json['totalTime'] ?? 0,
      totalTimeFormatted: json['totalTimeFormatted'] ?? '0m',
      topApps: apps,
      appsCount: json['appsCount'] ?? apps.length,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String().split('T')[0],
      'totalTime': totalMinutes,
      'totalTimeFormatted': totalTimeFormatted,
      'topApps': topApps.map((e) => e.toJson()).toList(),
      'appsCount': appsCount,
    };
  }

  /// Empty daily usage
  factory DailyUsage.empty(DateTime date) {
    return DailyUsage(
      date: date,
      totalMinutes: 0,
      totalTimeFormatted: '0m',
      topApps: [],
      appsCount: 0,
    );
  }

  @override
  String toString() {
    return 'DailyUsage(date: $date, totalMinutes: $totalMinutes, appsCount: $appsCount)';
  }
}
