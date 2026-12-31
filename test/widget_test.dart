import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seven/main.dart';
import 'package:seven/models/pillar_items.dart';
import 'package:seven/services/json_storage_service.dart';

void main() {
  testWidgets('Seven app renders 7 pillars and supports switching & CRUD', (
    WidgetTester tester,
  ) async {
    final storage = JsonStorageService(inMemoryOnly: true);
    await tester.runAsync(() => storage.init());

    await tester.pumpWidget(SevenApp(storageService: storage));
    await tester.pumpAndSettle();

    // Verify branding and bottom nav icons for all 7 pillars
    expect(find.text('SEVEN'), findsOneWidget);
    expect(find.byIcon(Icons.fitness_center_rounded), findsWidgets);
    expect(find.byIcon(Icons.restaurant_rounded), findsOneWidget);
    expect(find.byIcon(Icons.checkroom_rounded), findsOneWidget);
    expect(find.byIcon(Icons.groups_rounded), findsOneWidget);
    expect(find.byIcon(Icons.psychology_rounded), findsOneWidget);
    expect(find.byIcon(Icons.laptop_mac_rounded), findsOneWidget);
    expect(find.byIcon(Icons.trending_up_rounded), findsOneWidget);

    // Switch to MINDSET tab via bottom nav icon
    await tester.tap(find.byIcon(Icons.psychology_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Clarity & Resilience'), findsOneWidget);

    // Create a new task in MINDSET using the inline quick-capture bar
    await tester.enterText(find.byType(TextField).first, 'Meditate 15m');
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Meditate 15m'), findsOneWidget);

    // Switch to Habits section
    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.text('Add a daily habit...'), findsOneWidget);

    // Switch to Notes section
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    expect(find.text('Capture a quick note...'), findsOneWidget);

    // Open Settings & Export page
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('SETTINGS & EXPORT'), findsOneWidget);
    expect(find.text('fitness.json'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('growth.json'), 200);
    expect(find.text('growth.json'), findsOneWidget);
  });

  test('Habit streak calculation works accurately', () {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final habit = HabitItem(
      id: 'h1',
      title: 'Test Habit',
      completedDates: [formatDateKey(yesterday), formatDateKey(today)],
      createdAt: yesterday,
    );

    expect(habit.isCompletedToday, isTrue);
    expect(habit.currentStreak, 2);
    expect(habit.effectiveBestStreak, 2);
  });
}
