/// Validation utilities
class Validators {
  /// Validate username
  static String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your name';
    }
    if (value.trim().length > 30) {
      return 'Name must be 30 characters or less';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  /// Validate daily limit
  static String? validateDailyLimit(int? hours, int? minutes) {
    if (hours == null && minutes == null) {
      return 'Please set a daily limit';
    }
    final totalMinutes = (hours ?? 0) * 60 + (minutes ?? 0);
    if (totalMinutes <= 0) {
      return 'Daily limit must be greater than 0';
    }
    if (totalMinutes > 720) {
      // 12 hours
      return 'Daily limit cannot exceed 12 hours';
    }
    return null;
  }

  /// Check if email is valid (for future use)
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}
