import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_habit_pulse_app/habit_streak.dart';

void main() {
  test('calculates current and longest consecutive streaks', () {
    final logs = [
      const HabitLog(dateKey: '2026-12-18', completed: true),
      const HabitLog(dateKey: '2026-12-19', completed: true),
      const HabitLog(dateKey: '2026-12-20', completed: false),
      const HabitLog(dateKey: '2026-12-21', completed: true),
      const HabitLog(dateKey: '2026-12-22', completed: true),
      const HabitLog(dateKey: '2026-12-23', completed: true),
    ];

    final summary = calculateHabitStreak(logs, today: DateTime.utc(2026, 12, 23));

    expect(summary.currentStreak, 3);
    expect(summary.longestStreak, 3);
    expect(summary.completionRate, closeTo(0.8333, 0.001));
  });

  test('returns zeros for empty logs', () {
    final summary = calculateHabitStreak(const [], today: DateTime.utc(2026, 12, 23));
    expect(summary.currentStreak, 0);
    expect(summary.longestStreak, 0);
    expect(summary.completionRate, 0.0);
  });
}
