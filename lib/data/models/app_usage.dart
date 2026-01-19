/// Model for individual app usage details
class AppUsage {
  final String packageName;
  final String displayName;
  final int timeInMinutes;
  final String timeFormatted;

  AppUsage({
    required this.packageName,
    required this.displayName,
    required this.timeInMinutes,
    required this.timeFormatted,
  });

  factory AppUsage.fromJson(Map<String, dynamic> json) {
    return AppUsage(
      packageName: json['packageName'] ?? '',
      displayName: json['name'] ?? json['packageName'] ?? '',
      timeInMinutes: json['time'] ?? 0,
      timeFormatted: json['timeFormatted'] ?? '0m',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'packageName': packageName,
      'name': displayName,
      'time': timeInMinutes,
      'timeFormatted': timeFormatted,
    };
  }

  @override
  String toString() {
    return 'AppUsage(packageName: $packageName, displayName: $displayName, time: $timeInMinutes)';
  }
}
