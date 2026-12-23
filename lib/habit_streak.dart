/// Pure Dart domain model for calculating habit streaks and completion rates.
/// Ready to plug into Flutter / Riverpod state providers.

class HabitLog {
  const HabitLog({required this.dateKey, required this.completed});

  /// Normalized ISO day string (`YYYY-MM-DD`).
  final String dateKey;
  final bool completed;
}

class HabitStreakSummary {
  const HabitStreakSummary({
    required this.currentStreak,
    required this.longestStreak,
    required this.completionRate,
  });

  final int currentStreak;
  final int longestStreak;
  final double completionRate;
}

HabitStreakSummary calculateHabitStreak(List<HabitLog> logs, {required DateTime today}) {
  if (logs.isEmpty) {
    return const HabitStreakSummary(currentStreak: 0, longestStreak: 0, completionRate: 0.0);
  }

  final completedDays = <String>{
    for (final log in logs)
      if (log.completed) log.dateKey,
  };

  final completionRate = completedDays.length / logs.length;

  // Compute longest consecutive streak over sorted completed days.
  final sortedDates = completedDays
      .map(DateTime.parse)
      .toList()
    ..sort();

  var longest = 0;
  var run = 0;
  DateTime? previous;
  for (final day in sortedDates) {
    if (previous != null && day.difference(previous).inDays == 1) {
      run += 1;
    } else {
      run = 1;
    }
    if (run > longest) {
      longest = run;
    }
    previous = day;
  }

  // Compute current streak backwards from today (UTC calendar day).
  String formatDay(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  var current = 0;
  var cursor = DateTime.utc(today.year, today.month, today.day);
  while (completedDays.contains(formatDay(cursor))) {
    current += 1;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  return HabitStreakSummary(
    currentStreak: current,
    longestStreak: longest,
    completionRate: double.parse(completionRate.toStringAsFixed(4)),
  );
}
