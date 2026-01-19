/// Model for streak record history
class StreakRecord {
  final int length;
  final String startDate;
  final String endDate;
  final int timestamp;

  StreakRecord({
    required this.length,
    required this.startDate,
    required this.endDate,
    required this.timestamp,
  });

  factory StreakRecord.fromJson(Map<String, dynamic> json) {
    return StreakRecord(
      length: json['length'] ?? 0,
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      timestamp: json['timestamp'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'length': length,
      'startDate': startDate,
      'endDate': endDate,
      'timestamp': timestamp,
    };
  }

  @override
  String toString() {
    return 'StreakRecord(length: $length, startDate: $startDate, endDate: $endDate)';
  }
}

/// Model for streak statistics
class StreakStats {
  final int currentStreak;
  final int bestStreak;
  final int totalStreaks;
  final int totalDays;
  final double averageStreakLength;
  final List<StreakRecord> history;

  StreakStats({
    required this.currentStreak,
    required this.bestStreak,
    required this.totalStreaks,
    required this.totalDays,
    required this.averageStreakLength,
    required this.history,
  });

  factory StreakStats.empty() {
    return StreakStats(
      currentStreak: 0,
      bestStreak: 0,
      totalStreaks: 0,
      totalDays: 0,
      averageStreakLength: 0,
      history: [],
    );
  }

  factory StreakStats.fromJson(Map<String, dynamic> json) {
    final historyList = json['history'] != null
        ? (json['history'] as List)
              .map((e) => StreakRecord.fromJson(e as Map<String, dynamic>))
              .toList()
        : <StreakRecord>[];

    return StreakStats(
      currentStreak: json['currentStreak'] ?? 0,
      bestStreak: json['bestStreak'] ?? 0,
      totalStreaks: json['totalStreaks'] ?? 0,
      totalDays: json['totalDays'] ?? 0,
      averageStreakLength: (json['averageStreakLength'] ?? 0).toDouble(),
      history: historyList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'totalStreaks': totalStreaks,
      'totalDays': totalDays,
      'averageStreakLength': averageStreakLength,
      'history': history.map((e) => e.toJson()).toList(),
    };
  }

  @override
  String toString() {
    return 'StreakStats(current: $currentStreak, best: $bestStreak, total: $totalStreaks)';
  }
}
