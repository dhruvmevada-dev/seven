import 'package:material_ui/material_ui.dart';

import '../../models/pillar.dart';
import '../../models/pillar_items.dart';
import 'confirm_delete_dialog.dart';

enum TaskFilter { all, active, completed }

class TaskSection extends StatefulWidget {
  const TaskSection({
    super.key,
    required this.pillar,
    required this.tasks,
    required this.searchQuery,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
  });

  final PillarConfig pillar;
  final List<TaskItem> tasks;
  final String searchQuery;
  final ValueChanged<TaskItem> onToggleComplete;
  final ValueChanged<TaskItem> onEdit;
  final ValueChanged<TaskItem> onDelete;

  @override
  State<TaskSection> createState() => _TaskSectionState();
}

class _TaskSectionState extends State<TaskSection> {
  TaskFilter _filter = TaskFilter.all;

  Future<void> _confirmAndDelete(BuildContext context, TaskItem task) async {
    final confirmed = await showDeleteConfirmation(
      context: context,
      itemType: 'Task',
      itemTitle: task.title,
      accentColor: widget.pillar.accentColor,
    );
    if (confirmed) {
      widget.onDelete(task);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = widget.searchQuery.trim().toLowerCase();
    final filtered = widget.tasks.where((task) {
      if (_filter == TaskFilter.active && task.isCompleted) return false;
      if (_filter == TaskFilter.completed && !task.isCompleted) return false;
      if (query.isNotEmpty) {
        return task.title.toLowerCase().contains(query) ||
            task.description.toLowerCase().contains(query);
      }
      return true;
    }).toList();

    final activeCount = widget.tasks.where((t) => !t.isCompleted).length;
    final doneCount = widget.tasks.length - activeCount;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
          child: Row(
            children: [
              _FilterPill(
                label: 'All',
                count: widget.tasks.length,
                selected: _filter == TaskFilter.all,
                accentColor: widget.pillar.accentColor,
                onTap: () => setState(() => _filter = TaskFilter.all),
              ),
              const SizedBox(width: 10),
              _FilterPill(
                label: 'Active',
                count: activeCount,
                selected: _filter == TaskFilter.active,
                accentColor: widget.pillar.accentColor,
                onTap: () => setState(() => _filter = TaskFilter.active),
              ),
              const SizedBox(width: 10),
              _FilterPill(
                label: 'Done',
                count: doneCount,
                selected: _filter == TaskFilter.completed,
                accentColor: widget.pillar.accentColor,
                onTap: () => setState(() => _filter = TaskFilter.completed),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    query.isNotEmpty ? 'No matching tasks' : 'No tasks yet',
                    style: widget.pillar.bodyStyle(
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                  itemCount: filtered.length + 1,
                  separatorBuilder: (_, index) =>
                      SizedBox(height: index == filtered.length - 1 ? 28 : 10),
                  itemBuilder: (context, index) {
                    if (index == filtered.length) {
                      return const _ConsistentFooter();
                    }
                    final task = filtered[index];
                    return Dismissible(
                      key: ValueKey(task.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) => showDeleteConfirmation(
                        context: context,
                        itemType: 'Task',
                        itemTitle: task.title,
                        accentColor: widget.pillar.accentColor,
                      ),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFFF87171),
                          size: 20,
                        ),
                      ),
                      onDismissed: (_) => widget.onDelete(task),
                      child: _TaskCard(
                        pillar: widget.pillar,
                        task: task,
                        onToggle: () => widget.onToggleComplete(task),
                        onEdit: () => widget.onEdit(task),
                        onDelete: () => _confirmAndDelete(context, task),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    accentColor.withValues(alpha: 0.72),
                    accentColor,
                  ],
                )
              : null,
          color: selected ? null : const Color(0xFF15151C),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? accentColor.withValues(alpha: 0.9)
                : Colors.white.withValues(alpha: 0.08),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.38),
                    blurRadius: 14,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white.withValues(alpha: 0.85)
                    : Colors.white.withValues(alpha: 0.42),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.pillar,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final PillarConfig pillar;
  final TaskItem task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final priorityColor = switch (task.priority) {
      TaskPriority.high => const Color(0xFFF87171),
      TaskPriority.medium => pillar.accentColor,
      TaskPriority.low => Colors.white38,
    };

    final priorityLabel = switch (task.priority) {
      TaskPriority.high => 'High',
      TaskPriority.medium => 'Medium',
      TaskPriority.low => 'Low',
    };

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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: onToggle,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      color: task.isCompleted
                          ? pillar.accentColor
                          : Colors.transparent,
                      border: Border.all(
                        color: task.isCompleted
                            ? pillar.accentColor
                            : Colors.white.withValues(alpha: 0.35),
                        width: 1.8,
                      ),
                    ),
                    child: task.isCompleted
                        ? const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Color(0xFF0A0A0D),
                          )
                        : null,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: pillar.bodyStyle(
                        size: 15,
                        weight: FontWeight.w600,
                        color: task.isCompleted
                            ? Colors.white.withValues(alpha: 0.55)
                            : const Color(0xFFF5F5F7),
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            pillar.icon,
                            size: 13,
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              task.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: pillar.bodyStyle(
                                size: 13,
                                color: Colors.white.withValues(
                                  alpha: task.isCompleted ? 0.38 : 0.58,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (!task.isCompleted &&
                        (task.priority == TaskPriority.high ||
                            task.dueDate != null)) ...[
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          if (task.priority == TaskPriority.high) ...[
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: priorityColor,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              priorityLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: priorityColor,
                              ),
                            ),
                          ],
                          if (task.dueDate != null) ...[
                            if (task.priority == TaskPriority.high)
                              const SizedBox(width: 12),
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 11,
                              color: Colors.white.withValues(alpha: 0.45),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              formatDateKey(task.dueDate!),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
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
                tooltip: 'Delete task',
                visualDensity: VisualDensity.compact,
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsistentFooter extends StatelessWidget {
  const _ConsistentFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Divider(color: Colors.white.withValues(alpha: 0.08)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Icon(
                  Icons.emoji_events_outlined,
                  size: 24,
                  color: Colors.white.withValues(alpha: 0.28),
                ),
              ),
              Expanded(
                child: Divider(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'STAY CONSISTENT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.2,
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Small steps. Big results.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.32),
            ),
          ),
        ],
      ),
    );
  }
}

Future<TaskItem?> showTaskEditorSheet({
  required BuildContext context,
  required PillarConfig pillar,
  TaskItem? existing,
}) {
  final titleController = TextEditingController(text: existing?.title ?? '');
  final descController = TextEditingController(
    text: existing?.description ?? '',
  );
  var priority = existing?.priority ?? TaskPriority.medium;
  DateTime? dueDate = existing?.dueDate;

  return showModalBottomSheet<TaskItem>(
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
                  existing == null ? 'New Task' : 'Edit Task',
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
                    hintText: 'Task title',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descController,
                  maxLines: 2,
                  style: pillar.bodyStyle(size: 14),
                  decoration: const InputDecoration(
                    hintText: 'Notes or details (optional)',
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      'Priority',
                      style: pillar.bodyStyle(
                        size: 13,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ...TaskPriority.values.map((p) {
                      final selected = priority == p;
                      return GestureDetector(
                        onTap: () => setModalState(() => priority = p),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? pillar.accentColor.withValues(alpha: 0.18)
                                : const Color(0xFF1E1E26),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p.name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w400,
                              color: selected
                                  ? pillar.accentColor
                                  : Colors.white60,
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () async {
                        final now = DateTime.now();
                        final today = DateTime(now.year, now.month, now.day);
                        final initial =
                            dueDate != null && !dueDate!.isBefore(today)
                                ? dueDate!
                                : today;
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: initial,
                          firstDate: today,
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setModalState(() => dueDate = picked);
                        }
                      },
                      icon: Icon(
                        Icons.calendar_today_rounded,
                        size: 15,
                        color: pillar.accentColor,
                      ),
                      label: Text(
                        dueDate == null
                            ? 'Set due date'
                            : 'Due ${formatDateKey(dueDate!)}',
                        style: TextStyle(
                          color: pillar.accentColor,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (dueDate != null)
                      IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () => setModalState(() => dueDate = null),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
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
                    final result = (existing ??
                            TaskItem(
                              id: 't_${DateTime.now().microsecondsSinceEpoch}',
                              title: title,
                              createdAt: DateTime.now(),
                            ))
                        .copyWith(
                      title: title,
                      description: descController.text.trim(),
                      priority: priority,
                      dueDate: dueDate,
                      clearDueDate: dueDate == null,
                    );
                    Navigator.of(ctx).pop(result);
                  },
                  child: Text(
                    existing == null ? 'Add Task' : 'Save',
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
