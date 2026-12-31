enum TaskPriority { low, medium, high }

enum HabitFrequency { daily, weekly, everyNDays, customDays }

String formatDateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.priority = TaskPriority.medium,
    this.dueDate,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final TaskPriority priority;
  final DateTime? dueDate;
  final DateTime createdAt;

  TaskItem copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
    DateTime? createdAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      isCompleted: (json['isCompleted'] as bool?) ?? false,
      priority: TaskPriority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => TaskPriority.medium,
      ),
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'] as String)
          : null,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'priority': priority.name,
      'dueDate': dueDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class HabitItem {
  const HabitItem({
    required this.id,
    required this.title,
    this.frequency = HabitFrequency.daily,
    this.intervalDays = 2,
    this.customWeekdays = const [1, 3, 5],
    this.targetPerPeriod = 1,
    this.completedDates = const [],
    this.bestStreak = 0,
    required this.createdAt,
  });

  final String id;
  final String title;
  final HabitFrequency frequency;
  final int intervalDays;
  final List<int> customWeekdays;
  final int targetPerPeriod;
  final List<String> completedDates;
  final int bestStreak;
  final DateTime createdAt;

  static const _weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  String get cadenceLabel {
    switch (frequency) {
      case HabitFrequency.daily:
        return 'Daily';
      case HabitFrequency.weekly:
        return 'Weekly';
      case HabitFrequency.everyNDays:
        return 'Every $intervalDays days';
      case HabitFrequency.customDays:
        if (customWeekdays.isEmpty) return 'Custom days';
        final sorted = List<int>.from(customWeekdays)..sort();
        return sorted
            .where((d) => d >= 1 && d <= 7)
            .map((d) => _weekdayNames[d - 1])
            .join(', ');
    }
  }

  bool isCompletedOn(DateTime date) {
    return completedDates.contains(formatDateKey(date));
  }

  bool get isCompletedToday => isCompletedOn(DateTime.now());

  int get currentStreak {
    if (completedDates.isEmpty) return 0;
    final dateSet = completedDates.toSet();
    final today = DateTime.now();
    var cursor = DateTime(today.year, today.month, today.day);

    if (!dateSet.contains(formatDateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!dateSet.contains(formatDateKey(cursor))) {
        return 0;
      }
    }

    var streak = 0;
    while (dateSet.contains(formatDateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get effectiveBestStreak {
    final current = currentStreak;
    return current > bestStreak ? current : bestStreak;
  }

  HabitItem toggleDate(DateTime date) {
    final key = formatDateKey(date);
    final updated = List<String>.from(completedDates);
    if (updated.contains(key)) {
      updated.remove(key);
    } else {
      updated.add(key);
      updated.sort();
    }
    final next = copyWith(completedDates: updated);
    final nextStreak = next.currentStreak;
    return next.copyWith(
      bestStreak: nextStreak > bestStreak ? nextStreak : bestStreak,
    );
  }

  HabitItem copyWith({
    String? id,
    String? title,
    HabitFrequency? frequency,
    int? intervalDays,
    List<int>? customWeekdays,
    int? targetPerPeriod,
    List<String>? completedDates,
    int? bestStreak,
    DateTime? createdAt,
  }) {
    return HabitItem(
      id: id ?? this.id,
      title: title ?? this.title,
      frequency: frequency ?? this.frequency,
      intervalDays: intervalDays ?? this.intervalDays,
      customWeekdays: customWeekdays ?? this.customWeekdays,
      targetPerPeriod: targetPerPeriod ?? this.targetPerPeriod,
      completedDates: completedDates ?? this.completedDates,
      bestStreak: bestStreak ?? this.bestStreak,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory HabitItem.fromJson(Map<String, dynamic> json) {
    return HabitItem(
      id: json['id'] as String,
      title: json['title'] as String,
      frequency: HabitFrequency.values.firstWhere(
        (f) => f.name == json['frequency'],
        orElse: () => HabitFrequency.daily,
      ),
      intervalDays: (json['intervalDays'] as int?) ?? 2,
      customWeekdays: ((json['customWeekdays'] as List<dynamic>?) ?? [1, 3, 5])
          .map((e) => e as int)
          .toList(),
      targetPerPeriod: (json['targetPerPeriod'] as int?) ?? 1,
      completedDates: ((json['completedDates'] as List<dynamic>?) ?? [])
          .map((e) => e.toString())
          .toList(),
      bestStreak: (json['bestStreak'] as int?) ?? 0,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'frequency': frequency.name,
      'intervalDays': intervalDays,
      'customWeekdays': customWeekdays,
      'targetPerPeriod': targetPerPeriod,
      'completedDates': completedDates,
      'bestStreak': effectiveBestStreak,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class NoteItem {
  const NoteItem({
    required this.id,
    required this.title,
    this.content = '',
    this.tags = const [],
    this.isPinned = false,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final List<String> tags;
  final bool isPinned;
  final DateTime updatedAt;

  NoteItem copyWith({
    String? id,
    String? title,
    String? content,
    List<String>? tags,
    bool? isPinned,
    DateTime? updatedAt,
  }) {
    return NoteItem(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      isPinned: isPinned ?? this.isPinned,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory NoteItem.fromJson(Map<String, dynamic> json) {
    return NoteItem(
      id: json['id'] as String,
      title: json['title'] as String,
      content: (json['content'] as String?) ?? '',
      tags: ((json['tags'] as List<dynamic>?) ?? [])
          .map((e) => e.toString())
          .toList(),
      isPinned: (json['isPinned'] as bool?) ?? false,
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'tags': tags,
      'isPinned': isPinned,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class PillarData {
  const PillarData({
    required this.pillarId,
    this.tasks = const [],
    this.habits = const [],
    this.notes = const [],
  });

  final String pillarId;
  final List<TaskItem> tasks;
  final List<HabitItem> habits;
  final List<NoteItem> notes;

  PillarData copyWith({
    List<TaskItem>? tasks,
    List<HabitItem>? habits,
    List<NoteItem>? notes,
  }) {
    return PillarData(
      pillarId: pillarId,
      tasks: tasks ?? this.tasks,
      habits: habits ?? this.habits,
      notes: notes ?? this.notes,
    );
  }

  factory PillarData.fromJson(Map<String, dynamic> json, String fallbackId) {
    return PillarData(
      pillarId: (json['pillar'] as String?) ?? fallbackId,
      tasks: ((json['tasks'] as List<dynamic>?) ?? [])
          .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      habits: ((json['habits'] as List<dynamic>?) ?? [])
          .map((e) => HabitItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: ((json['notes'] as List<dynamic>?) ?? [])
          .map((e) => NoteItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pillar': pillarId,
      'tasks': tasks.map((t) => t.toJson()).toList(),
      'habits': habits.map((h) => h.toJson()).toList(),
      'notes': notes.map((n) => n.toJson()).toList(),
    };
  }
}
