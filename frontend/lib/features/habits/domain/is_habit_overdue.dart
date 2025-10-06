/// Result of checking if a habit is overdue
class OverdueResult {
  final bool overdue;
  final bool atRisk;
  final DateTime? overdueSince;

  const OverdueResult({
    required this.overdue,
    required this.atRisk,
    this.overdueSince,
  });
}

/// Utility class for determining if habits are overdue
class IsHabitOverdue {
  /// Generate a day key in the format used by the app
  static String _dayKey(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  /// Get the end of day timestamp for a given date
  static DateTime _endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  /// Check if a habit is overdue based on its schedule and completion status
  static OverdueResult isHabitOverdue(
    Map<String, dynamic> habit, {
    DateTime? now,
    required Set<String> completedDays,
  }) {
    final currentTime = now ?? DateTime.now();
    final today = DateTime(
      currentTime.year,
      currentTime.month,
      currentTime.day,
    );

    // Get the most recent expected occurrence
    final lastExpected = _getLastExpectedOccurrence(habit, today);

    if (lastExpected == null) {
      return const OverdueResult(overdue: false, atRisk: false);
    }

    // Check if the last expected occurrence is in the past
    final endOfLastExpected = _endOfDay(lastExpected);
    if (currentTime.isBefore(endOfLastExpected)) {
      return const OverdueResult(overdue: false, atRisk: false);
    }

    // Check if the habit was completed for the last expected occurrence
    final lastExpectedKey = _dayKey(lastExpected);
    final wasCompleted = completedDays.contains(lastExpectedKey);

    if (wasCompleted) {
      return const OverdueResult(overdue: false, atRisk: false);
    }

    // Habit is overdue
    final currentStreak = habit['currentStreak'] ?? 0;
    final atRisk = currentStreak > 0;

    return OverdueResult(
      overdue: true,
      atRisk: atRisk,
      overdueSince: endOfLastExpected,
    );
  }

  /// Get the most recent expected occurrence for a habit
  static DateTime? _getLastExpectedOccurrence(
    Map<String, dynamic> habit,
    DateTime today,
  ) {
    final frequency = habit['frequency'] ?? 'daily';

    switch (frequency.toLowerCase()) {
      case 'daily':
        return _getLastDailyOccurrence(today);
      case 'weekdays':
        return _getLastWeekdaysOccurrence(today);
      case '3x/week':
      case '2x/week':
      case '4x/week':
      case '5x/week':
        return _getLastTimesPerWeekOccurrence(habit, today);
      default:
        return _getLastDailyOccurrence(today);
    }
  }

  /// Get last expected daily occurrence
  static DateTime _getLastDailyOccurrence(DateTime today) {
    return today.subtract(const Duration(days: 1));
  }

  /// Get last expected weekdays occurrence (Monday-Friday)
  static DateTime? _getLastWeekdaysOccurrence(DateTime today) {
    // Find the most recent weekday (Monday=1, Friday=5)
    for (int i = 1; i <= 7; i++) {
      final checkDate = today.subtract(Duration(days: i));
      if (checkDate.weekday >= 1 && checkDate.weekday <= 5) {
        return checkDate;
      }
    }

    return null;
  }

  /// Get last expected times per week occurrence
  static DateTime? _getLastTimesPerWeekOccurrence(
    Map<String, dynamic> habit,
    DateTime today,
  ) {
    final days = habit['days'] as List<dynamic>? ?? ['M', 'T', 'W', 'Th', 'F'];

    // Convert day abbreviations to weekday numbers
    final expectedWeekdays = <int>{};
    for (final day in days) {
      switch (day) {
        case 'M':
          expectedWeekdays.add(1);
          break;
        case 'T':
          expectedWeekdays.add(2);
          break;
        case 'W':
          expectedWeekdays.add(3);
          break;
        case 'Th':
          expectedWeekdays.add(4);
          break;
        case 'F':
          expectedWeekdays.add(5);
          break;
        case 'S':
          expectedWeekdays.add(6);
          break;
        case 'Su':
          expectedWeekdays.add(7);
          break;
      }
    }

    // Find the most recent expected weekday
    for (int i = 1; i <= 7; i++) {
      final checkDate = today.subtract(Duration(days: i));
      if (expectedWeekdays.contains(checkDate.weekday)) {
        return checkDate;
      }
    }

    return null;
  }
}
