import 'package:flutter/material.dart';
import 'habit_streak.dart';

void main() {
  runApp(const HabitPulseApp());
}

class HabitItem {
  HabitItem({
    required this.id,
    required this.title,
    required this.category,
    required this.logs,
  });

  final String id;
  final String title;
  final String category;
  final List<HabitLog> logs;
}

class HabitPulseApp extends StatelessWidget {
  const HabitPulseApp({super.key, this.today});

  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Pulse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.dark,
        ),
      ),
      home: HabitPulseHomePage(today: today ?? DateTime.now().toUtc()),
    );
  }
}

class HabitPulseHomePage extends StatefulWidget {
  const HabitPulseHomePage({super.key, required this.today});

  final DateTime today;

  @override
  State<HabitPulseHomePage> createState() => _HabitPulseHomePageState();
}

class _HabitPulseHomePageState extends State<HabitPulseHomePage> {
  late final String _todayKey;
  late final List<HabitItem> _habits;

  @override
  void initState() {
    super.initState();
    _todayKey = _formatDay(widget.today);
    final yesterday = _formatDay(widget.today.subtract(const Duration(days: 1)));
    final twoDaysAgo = _formatDay(widget.today.subtract(const Duration(days: 2)));

    _habits = [
      HabitItem(
        id: 'h-1',
        title: 'Read 20 pages',
        category: 'Learning',
        logs: [
          HabitLog(dateKey: twoDaysAgo, completed: true),
          HabitLog(dateKey: yesterday, completed: true),
          HabitLog(dateKey: _todayKey, completed: false),
        ],
      ),
      HabitItem(
        id: 'h-2',
        title: 'Strength training',
        category: 'Health',
        logs: [
          HabitLog(dateKey: twoDaysAgo, completed: true),
          HabitLog(dateKey: yesterday, completed: true),
          HabitLog(dateKey: _todayKey, completed: true),
        ],
      ),
      HabitItem(
        id: 'h-3',
        title: 'Deep work block (90m)',
        category: 'Focus',
        logs: [
          HabitLog(dateKey: yesterday, completed: true),
          HabitLog(dateKey: _todayKey, completed: false),
        ],
      ),
    ];
  }

  static String _formatDay(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  bool _isDoneToday(HabitItem item) {
    return item.logs.any((l) => l.dateKey == _todayKey && l.completed);
  }

  void _toggleToday(HabitItem item) {
    setState(() {
      final idx = item.logs.indexWhere((l) => l.dateKey == _todayKey);
      if (idx >= 0) {
        final next = !item.logs[idx].completed;
        item.logs[idx] = HabitLog(dateKey: _todayKey, completed: next);
      } else {
        item.logs.add(HabitLog(dateKey: _todayKey, completed: true));
      }
    });
  }

  void _removeHabit(HabitItem item) {
    setState(() {
      _habits.removeWhere((h) => h.id == item.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed "${item.title}"')),
    );
  }

  Future<void> _showAddHabitDialog() async {
    final titleController = TextEditingController();
    final categoryController = TextEditingController(text: 'General');

    final created = await showDialog<HabitItem>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Habit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('habit-title-field'),
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Habit name'),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('habit-category-field'),
              controller: categoryController,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('habit-save-btn'),
            onPressed: () {
              final title = titleController.text.trim();
              if (title.isEmpty) return;
              final category = categoryController.text.trim().isEmpty
                  ? 'General'
                  : categoryController.text.trim();
              Navigator.of(context).pop(
                HabitItem(
                  id: 'h-${DateTime.now().microsecondsSinceEpoch}',
                  title: title,
                  category: category,
                  logs: [HabitLog(dateKey: _todayKey, completed: false)],
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (created != null) {
      setState(() => _habits.add(created));
    }
  }

  @override
  Widget build(BuildContext context) {
    final summaries = _habits
        .map((h) => calculateHabitStreak(h.logs, today: widget.today))
        .toList();
    final bestStreak = summaries.isEmpty
        ? 0
        : summaries.map((s) => s.longestStreak).reduce((a, b) => a > b ? a : b);
    final avgCompletion = summaries.isEmpty
        ? 0.0
        : summaries.map((s) => s.completionRate).reduce((a, b) => a + b) /
            summaries.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Pulse'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-habit-fab'),
        onPressed: _showAddHabitDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Habit'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'Active Habits',
                  value: '${_habits.length}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  label: 'Best Streak',
                  value: '$bestStreak d',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  label: 'Avg Rate',
                  value: '${(avgCompletion * 100).round()}%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_habits.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No habits yet. Tap "New Habit" to start tracking streaks.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          for (final item in _habits) ...[
            _HabitCard(
              item: item,
              doneToday: _isDoneToday(item),
              summary: calculateHabitStreak(item.logs, today: widget.today),
              onToggle: () => _toggleToday(item),
              onDelete: () => _removeHabit(item),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 72),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.item,
    required this.doneToday,
    required this.summary,
    required this.onToggle,
    required this.onDelete,
  });

  final HabitItem item;
  final bool doneToday;
  final HabitStreakSummary summary;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Checkbox(
          key: Key('toggle-${item.id}'),
          value: doneToday,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          item.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: doneToday ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${item.category} · Streak: ${summary.currentStreak}d (best ${summary.longestStreak}d) · ${(summary.completionRate * 100).round()}%',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Delete habit',
          onPressed: onDelete,
        ),
      ),
    );
  }
}
