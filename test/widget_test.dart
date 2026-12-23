import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_habit_pulse_app/main.dart';

void main() {
  testWidgets('renders habits, toggles today streak, and adds a new habit', (tester) async {
    await tester.pumpWidget(HabitPulseApp(today: DateTime.utc(2026, 12, 23)));

    expect(find.text('Habit Pulse'), findsOneWidget);
    expect(find.text('Read 20 pages'), findsOneWidget);
    expect(find.text('Learning · Streak: 0d (best 2d) · 67%'), findsOneWidget);

    // Toggle today for "Read 20 pages" -> streak jumps to 3d and rate to 100%.
    await tester.tap(find.byKey(const Key('toggle-h-1')));
    await tester.pump();
    expect(find.text('Learning · Streak: 3d (best 3d) · 100%'), findsOneWidget);

    // Add a new habit through the dialog.
    await tester.tap(find.byKey(const Key('add-habit-fab')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('habit-title-field')), 'Morning walk');
    await tester.enterText(find.byKey(const Key('habit-category-field')), 'Health');
    await tester.tap(find.byKey(const Key('habit-save-btn')));
    await tester.pumpAndSettle();

    expect(find.text('Morning walk'), findsOneWidget);
  });
}
