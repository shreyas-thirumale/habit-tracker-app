import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/habits/domain/is_habit_overdue.dart';

void main() {
  group('IsHabitOverdue', () {
    test('should detect daily habit as overdue', () {
      final habit = {
        'title': 'Test Habit',
        'frequency': 'daily',
        'currentStreak': 5,
      };
      
      final completedDays = <String>{};
      final result = IsHabitOverdue.isHabitOverdue(habit, completedDays: completedDays);
      
      expect(result.overdue, true);
      expect(result.atRisk, true);
    });

    test('should not detect completed habit as overdue', () {
      final habit = {
        'title': 'Test Habit',
        'frequency': 'daily',
        'currentStreak': 5,
      };
      
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      final yesterdayKey = "${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}";
      
      final completedDays = <String>{yesterdayKey};
      final result = IsHabitOverdue.isHabitOverdue(habit, completedDays: completedDays);
      
      expect(result.overdue, false);
      expect(result.atRisk, false);
    });

    test('should handle habit with no streak as not at risk', () {
      final habit = {
        'title': 'Test Habit',
        'frequency': 'daily',
        'currentStreak': 0,
      };
      
      final completedDays = <String>{};
      final result = IsHabitOverdue.isHabitOverdue(habit, completedDays: completedDays);
      
      expect(result.overdue, true);
      expect(result.atRisk, false);
    });

    test('should handle weekdays frequency', () {
      final habit = {
        'title': 'Test Habit',
        'frequency': 'weekdays',
        'currentStreak': 3,
      };
      
      final completedDays = <String>{};
      final result = IsHabitOverdue.isHabitOverdue(habit, completedDays: completedDays);
      
      // Should be overdue if it's a weekday and not completed
      expect(result.overdue, true);
      expect(result.atRisk, true);
    });

    test('should handle times per week frequency', () {
      final habit = {
        'title': 'Test Habit',
        'frequency': '3x/week',
        'days': ['M', 'W', 'F'],
        'currentStreak': 2,
      };
      
      final completedDays = <String>{};
      final result = IsHabitOverdue.isHabitOverdue(habit, completedDays: completedDays);
      
      // Should be overdue if it's an expected day and not completed
      expect(result.overdue, true);
      expect(result.atRisk, true);
    });
  });
}
