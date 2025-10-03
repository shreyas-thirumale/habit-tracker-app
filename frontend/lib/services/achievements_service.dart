import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/logger.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final bool unlocked;
  final DateTime? unlockedAt;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    this.unlocked = false,
    this.unlockedAt,
  });

  Achievement copyWith({bool? unlocked, DateTime? unlockedAt}) {
    return Achievement(
      id: id,
      title: title,
      description: description,
      unlocked: unlocked ?? this.unlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }
}

class AchievementsService {
  static const String firstCompletionId = 'first_completion';
  static const String streak5Id = 'streak_5';

  static final Map<String, Achievement> defaults = {
    firstCompletionId: const Achievement(
      id: firstCompletionId,
      title: 'First Habit Completed',
      description: 'Complete any habit at least once.',
    ),
    streak5Id: const Achievement(
      id: streak5Id,
      title: '5-Day Streak',
      description: 'Maintain a 5-day consecutive streak on any habit.',
    ),
  };

  static Future<Map<String, Achievement>> loadAchievements() async {
    try {
      final user = AuthService.user;
      if (user == null) return defaults;
      final doc = await AuthService.userDoc.get();
      final data = doc.data() as Map<String, dynamic>? ?? {};
      final ach = Map<String, Achievement>.from(defaults);

      final raw = data['achievements'] as Map<String, dynamic>?;
      if (raw != null) {
        raw.forEach((key, value) {
          final def = ach[key];
          if (def != null) {
            final unlocked = (value['unlocked'] as bool?) ?? false;
            final unlockedAtStr = value['unlockedAt'] as String?;
            DateTime? unlockedAt;
            if (unlockedAtStr != null) {
              unlockedAt = DateTime.tryParse(unlockedAtStr);
            }
            ach[key] = def.copyWith(
              unlocked: unlocked,
              unlockedAt: unlockedAt,
            );
          }
        });
      }

      return ach;
    } catch (e) {
      Log.e('loadAchievements failed', e);
      return defaults;
    }
  }

  static Future<void> unlock(String id) async {
    try {
      final user = AuthService.user;
      if (user == null) return;
      final now = DateTime.now().toIso8601String();
      await AuthService.userDoc.set({
        'achievements': {
          id: {'unlocked': true, 'unlockedAt': now}
        }
      }, SetOptions(merge: true));
    } catch (e) {
      Log.e('unlock achievement failed: $id', e);
    }
  }

  // Evaluates and unlocks achievements based on provided data
  static Future<void> evaluate({
    required bool anyHabitCompletedToday,
    required int maxCurrentStreak,
  }) async {
    if (anyHabitCompletedToday) {
      await unlock(firstCompletionId);
    }
    if (maxCurrentStreak >= 5) {
      await unlock(streak5Id);
    }
  }
}



