/// Utility class for time formatting
class TimeFormatter {
  /// Format minutes to readable format (e.g., "2h 30m")
  static String formatMinutes(int totalMinutes) {
    if (totalMinutes <= 0) return '0m';

    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}m';
    }
  }

  /// Format duration to readable format
  static String formatDuration(Duration duration) {
    return formatMinutes(duration.inMinutes);
  }

  /// Format hours and minutes separately (for time picker)
  static String formatHoursMinutes(int hours, int minutes) {
    final parts = <String>[];
    if (hours > 0) parts.add('${hours}h');
    if (minutes > 0 || hours == 0) parts.add('${minutes}m');
    return parts.join(' ');
  }

  /// Parse formatted time string back to minutes
  static int parseFormattedTime(String formatted) {
    final hourMatch = RegExp(r'(\d+)h').firstMatch(formatted);
    final minuteMatch = RegExp(r'(\d+)m').firstMatch(formatted);

    int hours = 0;
    int minutes = 0;

    if (hourMatch != null) {
      hours = int.parse(hourMatch.group(1)!);
    }
    if (minuteMatch != null) {
      minutes = int.parse(minuteMatch.group(1)!);
    }

    return (hours * 60) + minutes;
  }

  /// Get day name from date
  static String getDayName(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  /// Get full day name from date
  static String getFullDayName(DateTime date) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[date.weekday - 1];
  }

  /// Format date to readable string
  static String formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  /// Format date range
  static String formatDateRange(DateTime start, DateTime end) {
    return '${formatDate(start)} - ${formatDate(end)}';
  }

  /// Check if two dates are the same day
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Check if date is today
  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  /// Check if date is yesterday
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(date, yesterday);
  }

  /// Get date string in yyyy-MM-dd format
  static String toDateString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Parse date string from yyyy-MM-dd format
  static DateTime fromDateString(String dateString) {
    final parts = dateString.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
