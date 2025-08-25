/// Constants for the habit tracker app
class HabitConstants {
  // Overdue grace period (end of day)
  static const int overdueGraceHours = 23;
  static const int overdueGraceMinutes = 59;
  static const int overdueGraceSeconds = 59;
  
  // Default habit frequencies
  static const List<String> frequencies = ['daily', 'weekly', 'monthly'];
  
  // Default habit categories
  static const List<String> categories = [
    'general',
    'health',
    'fitness', 
    'productivity',
    'learning',
    'sleep',
  ];
  
  // Streak thresholds
  static const int minStreakForAtRisk = 1;
  static const int lookbackDaysForStreak = 60;
}
