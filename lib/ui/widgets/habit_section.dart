import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/pillar.dart';
import '../../models/pillar_items.dart';
import 'confirm_delete_dialog.dart';

class HabitSection extends StatelessWidget {
  const HabitSection({
    super.key,
    required this.pillar,
    required this.habits,
    required this.searchQuery,
    required this.onToggleDate,
    required this.onEdit,
    required this.onDelete,
  });

  final PillarConfig pillar;
  final List<HabitItem> habits;
  final String searchQuery;
  final void Function(HabitItem habit, DateTime date) onToggleDate;
  final ValueChanged<HabitItem> onEdit;
  final ValueChanged<HabitItem> onDelete;

  Future<void> _confirmAndDelete(BuildContext context, HabitItem habit) async {
    final confirmed = await showDeleteConfirmation(
      context: context,
      itemType: 'Habit',
      itemTitle: habit.title,
      accentColor: pillar.accentColor,
    );
    if (confirmed) {
      onDelete(habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = searchQuery.trim().toLowerCase();
    final filtered = habits.where((h) {
      if (query.isEmpty) return true;
      return h.title.toLowerCase().contains(query);
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          query.isNotEmpty ? 'No matching habits' : 'No habits yet',
          style: pillar.bodyStyle(
            size: 14,
            color: Colors.white.withValues(alpha: 0.4),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final habit = filtered[index];
        return _HabitCard(
          pillar: pillar,
          habit: habit,
          onToggleDate: (date) => onToggleDate(habit, date),
          onEdit: () => onEdit(habit),
          onDelete: () => _confirmAndDelete(context, habit),
        );
      },
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.pillar,
    required this.habit,
    required this.onToggleDate,
    required this.onEdit,
    required this.onDelete,
  });

  final PillarConfig pillar;
  final HabitItem habit;
  final ValueChanged<DateTime> onToggleDate;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final completedToday = habit.isCompletedToday;
    final streak = habit.currentStreak;
    final best = habit.effectiveBestStreak;

    final last7Days = List.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - i)),
    );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF13131A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => onToggleDate(today),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: completedToday
                            ? pillar.accentColor
                            : Colors.transparent,
                        border: Border.all(
                          color: completedToday
                              ? pillar.accentColor
                              : Colors.white.withValues(alpha: 0.35),
                          width: 1.8,
                        ),
                      ),
                      child: completedToday
                          ? const Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: Color(0xFF0A0A0D),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.title,
                          style: pillar.bodyStyle(
                            size: 15,
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${habit.cadenceLabel}  •  ${streak}d streak  •  best ${best}d',
                          style: pillar.bodyStyle(
                            size: 12,
                            color: streak > 0
                                ? pillar.accentColor
                                : Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    onPressed: onDelete,
                    tooltip: 'Delete habit',
                    visualDensity: VisualDensity.compact,
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 19,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: last7Days.map((date) {
                  final done = habit.isCompletedOn(date);
                  final isToday = formatDateKey(date) == formatDateKey(today);
                  final label = _dayLetters[date.weekday - 1];
                  return GestureDetector(
                    onTap: () => onToggleDate(date),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        children: [
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight:
                                  isToday ? FontWeight.w700 : FontWeight.w400,
                              color: isToday
                                  ? pillar.accentColor
                                  : Colors.white.withValues(alpha: 0.4),
                            ),
                          ),
                          const SizedBox(height: 5),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: done
                                  ? pillar.accentColor
                                  : const Color(0xFF1A1A23),
                              border: isToday && !done
                                  ? Border.all(
                                      color: pillar.accentColor.withValues(
                                        alpha: 0.55,
                                      ),
                                    )
                                  : null,
                            ),
                            child: done
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: Color(0xFF0A0A0D),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<HabitItem?> showHabitEditorSheet({
  required BuildContext context,
  required PillarConfig pillar,
  HabitItem? existing,
}) {
  final titleController = TextEditingController(text: existing?.title ?? '');
  var frequency = existing?.frequency ?? HabitFrequency.daily;
  final intervalController = TextEditingController(
    text: '${existing?.intervalDays ?? 2}',
  );
  final customWeekdays = List<int>.from(existing?.customWeekdays ?? [1, 3, 5]);
  const dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  return showModalBottomSheet<HabitItem>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF14141B),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? 'New Habit' : 'Edit Habit',
                  style: pillar.bodyStyle(
                    size: 17,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: titleController,
                  autofocus: true,
                  style: pillar.bodyStyle(size: 15),
                  decoration: const InputDecoration(
                    hintText: 'Habit name (e.g., 10,000 steps)',
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Cadence',
                  style: pillar.bodyStyle(
                    size: 13,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: HabitFrequency.values.map((f) {
                    final selected = frequency == f;
                    final label = switch (f) {
                      HabitFrequency.daily => 'Daily',
                      HabitFrequency.weekly => 'Weekly',
                      HabitFrequency.everyNDays => 'Every Nth day',
                      HabitFrequency.customDays => 'Custom days',
                    };
                    return GestureDetector(
                      onTap: () => setModalState(() => frequency = f),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? pillar.accentColor.withValues(alpha: 0.2)
                              : const Color(0xFF1E1E26),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected
                                ? pillar.accentColor
                                : Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                            color: selected
                                ? pillar.accentColor
                                : Colors.white70,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (frequency == HabitFrequency.everyNDays) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        'Repeat every',
                        style: pillar.bodyStyle(
                          size: 13.5,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 72,
                        child: TextField(
                          controller: intervalController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: pillar.bodyStyle(
                            size: 15,
                            weight: FontWeight.w700,
                            color: pillar.accentColor,
                          ),
                          decoration: const InputDecoration(
                            hintText: '2',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'days',
                        style: pillar.bodyStyle(
                          size: 13.5,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ],
                if (frequency == HabitFrequency.customDays) ...[
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (index) {
                      final weekday = index + 1;
                      final selected = customWeekdays.contains(weekday);
                      return GestureDetector(
                        onTap: () {
                          setModalState(() {
                            if (selected && customWeekdays.length > 1) {
                              customWeekdays.remove(weekday);
                            } else if (!selected) {
                              customWeekdays.add(weekday);
                            }
                          });
                        },
                        child: Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected
                                ? pillar.accentColor
                                : const Color(0xFF1E1E26),
                            border: Border.all(
                              color: selected
                                  ? pillar.accentColor
                                  : Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          child: Text(
                            dayLetters[index],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? const Color(0xFF0A0A0D)
                                  : Colors.white70,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: pillar.accentColor,
                    foregroundColor: const Color(0xFF0A0A0D),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final title = titleController.text.trim();
                    if (title.isEmpty) return;
                    final parsedInterval =
                        (int.tryParse(intervalController.text.trim()) ?? 2)
                            .clamp(1, 365);
                    final result = (existing ??
                            HabitItem(
                              id: 'h_${DateTime.now().microsecondsSinceEpoch}',
                              title: title,
                              createdAt: DateTime.now(),
                            ))
                        .copyWith(
                      title: title,
                      frequency: frequency,
                      intervalDays: parsedInterval,
                      customWeekdays: List<int>.from(customWeekdays)..sort(),
                    );
                    Navigator.of(ctx).pop(result);
                  },
                  child: Text(
                    existing == null ? 'Add Habit' : 'Save',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
