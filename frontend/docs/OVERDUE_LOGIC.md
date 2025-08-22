# Overdue Habit Logic

## Overview
The overdue detection system identifies habits that have missed their scheduled completion window and are at risk of breaking streaks.

## How It Works

### 1. Overdue Definition
A habit is considered "overdue" when:
- Its scheduled due date/window has passed (end of day: 23:59:59)
- The habit was not completed for that occurrence
- The current time is after the grace period

### 2. Schedule Types Supported
- **Daily**: Expected every day
- **Weekdays**: Expected on specific weekdays (Monday-Friday)
- **Times per week**: Expected on specific days (e.g., 3x/week on M, W, F)

### 3. At-Risk Detection
A habit is "at risk" when:
- It is overdue
- It has an active streak (currentStreak > 0)

### 4. Visual Indicators
- **Orange border and background** for overdue habits
- **Warning icon** next to overdue habits
- **"Complete now to keep your streak" hint text** under overdue habit titles
- **"at risk" pill** on streak badges for overdue habits with active streaks

## Implementation Details

### OverdueResult Class
```dart
class OverdueResult {
  final bool overdue;           // Is the habit overdue?
  final DateTime? overdueSince; // When did it become overdue?
  final bool atRisk;            // Is it at risk of breaking streak?
}
```

### Usage Example
```dart
final overdueResult = IsHabitOverdue.isHabitOverdue(
  habit,
  completedDays: completedDaysSet,
);

if (overdueResult.overdue) {
  // Show overdue indicators
  if (overdueResult.atRisk) {
    // Show at-risk indicators
  }
}
```

## Testing
Run the tests with:
```bash
flutter test test/utils/is_habit_overdue_test.dart
```

## Files Modified
- `frontend/lib/features/habits/domain/is_habit_overdue.dart` - Core overdue logic
- `frontend/lib/features/habits/data/habits_service.dart` - Firestore operations
- `frontend/lib/features/habits/presentation/widgets/edit_habit_dialog.dart` - Enhanced edit dialog
- `frontend/lib/features/habits/presentation/widgets/confirm_delete_dialog.dart` - Delete confirmation
- `frontend/lib/features/habits/presentation/pages/daily_tracker_screen.dart` - Main UI integration
- `frontend/lib/features/habits/habits.dart` - Barrel exports
- `frontend/lib/utils/constants.dart` - Centralized constants
- `frontend/test/utils/is_habit_overdue_test.dart` - Unit tests
