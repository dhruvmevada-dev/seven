import 'package:material_ui/material_ui.dart';

import '../models/pillar.dart';
import '../models/pillar_items.dart';
import '../services/json_storage_service.dart';
import 'widgets/habit_section.dart';
import 'widgets/note_section.dart';
import 'widgets/task_section.dart';

enum PillarSectionTab { tasks, habits, notes }

class PillarView extends StatefulWidget {
  const PillarView({
    super.key,
    required this.pillar,
    required this.storage,
    required this.searchQuery,
  });

  final PillarConfig pillar;
  final JsonStorageService storage;
  final String searchQuery;

  @override
  State<PillarView> createState() => _PillarViewState();
}

class _PillarViewState extends State<PillarView> {
  PillarSectionTab _activeSection = PillarSectionTab.tasks;
  final TextEditingController _quickAddController = TextEditingController();

  @override
  void dispose() {
    _quickAddController.dispose();
    super.dispose();
  }

  Future<void> _submitQuickAdd() async {
    final text = _quickAddController.text.trim();
    if (text.isEmpty) {
      await _openFullEditor(context);
      return;
    }

    final now = DateTime.now();
    switch (_activeSection) {
      case PillarSectionTab.tasks:
        await widget.storage.addTask(
          widget.pillar.type,
          TaskItem(
            id: 't_${now.microsecondsSinceEpoch}',
            title: text,
            createdAt: now,
          ),
        );
      case PillarSectionTab.habits:
        await widget.storage.addHabit(
          widget.pillar.type,
          HabitItem(
            id: 'h_${now.microsecondsSinceEpoch}',
            title: text,
            createdAt: now,
          ),
        );
      case PillarSectionTab.notes:
        await widget.storage.addNote(
          widget.pillar.type,
          NoteItem(
            id: 'n_${now.microsecondsSinceEpoch}',
            title: text,
            updatedAt: now,
          ),
        );
    }

    _quickAddController.clear();
  }

  Future<void> _openFullEditor(BuildContext context) async {
    switch (_activeSection) {
      case PillarSectionTab.tasks:
        final created = await showTaskEditorSheet(
          context: context,
          pillar: widget.pillar,
        );
        if (created != null) {
          await widget.storage.addTask(widget.pillar.type, created);
        }
      case PillarSectionTab.habits:
        final created = await showHabitEditorSheet(
          context: context,
          pillar: widget.pillar,
        );
        if (created != null) {
          await widget.storage.addHabit(widget.pillar.type, created);
        }
      case PillarSectionTab.notes:
        final created = await showNoteEditorSheet(
          context: context,
          pillar: widget.pillar,
        );
        if (created != null) {
          await widget.storage.addNote(widget.pillar.type, created);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.storage.dataFor(widget.pillar.type);
    final completedTasks = data.tasks.where((t) => t.isCompleted).length;
    final habitsDoneToday = data.habits.where((h) => h.isCompletedToday).length;
    final totalTrackable = data.tasks.length + data.habits.length;
    final doneTrackable = completedTasks + habitsDoneToday;
    final progress =
        totalTrackable == 0 ? 0.0 : doneTrackable / totalTrackable;

    final quickHint = switch (_activeSection) {
      PillarSectionTab.tasks => 'Add a task...',
      PillarSectionTab.habits => 'Add a daily habit...',
      PillarSectionTab.notes => 'Capture a quick note...',
    };

    return Theme(
      data: widget.pillar.buildTheme(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Pillar Banner Card (rich radial glow + wave arcs + glowing progress)
          Container(
            margin: const EdgeInsets.fromLTRB(18, 8, 18, 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [
                  const Color(0xFF101015),
                  const Color(0xFF14141B),
                  widget.pillar.accentColor.withValues(alpha: 0.28),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
              border: Border.all(
                color: widget.pillar.accentColor.withValues(alpha: 0.28),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.pillar.accentColor.withValues(alpha: 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _BannerWavePainter(
                      color: widget.pillar.accentColor,
                    ),
                  ),
                ),
                Positioned(
                  right: -8,
                  top: 6,
                  child: Transform.rotate(
                    angle: -0.28,
                    child: Icon(
                      widget.pillar.icon,
                      size: 98,
                      color: widget.pillar.accentColor.withValues(alpha: 0.22),
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.55),
                          blurRadius: 18,
                          offset: const Offset(-4, 6),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            widget.pillar.icon,
                            color: widget.pillar.accentColor,
                            size: 28,
                            shadows: [
                              Shadow(
                                color: widget.pillar.accentColor.withValues(
                                  alpha: 0.7,
                                ),
                                blurRadius: 14,
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.pillar.title,
                                  style: widget.pillar.headingStyle(
                                    size: 22,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.pillar.subtitle,
                                  style: widget.pillar.bodyStyle(
                                    size: 13,
                                    color: Colors.white.withValues(alpha: 0.65),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: progress.clamp(0.0, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    gradient: LinearGradient(
                                      colors: [
                                        widget.pillar.accentColor,
                                        Color.lerp(
                                              widget.pillar.accentColor,
                                              Colors.white,
                                              0.25,
                                            ) ??
                                            widget.pillar.accentColor,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: widget.pillar.accentColor
                                            .withValues(alpha: 0.6),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            '${(progress * 100).round()}%',
                            style: widget.pillar.bodyStyle(
                              size: 13.5,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Section Tabs with accent pill badge & underline
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                _SectionTab(
                  label: 'Tasks',
                  count: data.tasks.length,
                  selected: _activeSection == PillarSectionTab.tasks,
                  accentColor: widget.pillar.accentColor,
                  onTap: () =>
                      setState(() => _activeSection = PillarSectionTab.tasks),
                ),
                const SizedBox(width: 24),
                _SectionTab(
                  label: 'Habits',
                  count: data.habits.length,
                  selected: _activeSection == PillarSectionTab.habits,
                  accentColor: widget.pillar.accentColor,
                  onTap: () =>
                      setState(() => _activeSection = PillarSectionTab.habits),
                ),
                const SizedBox(width: 24),
                _SectionTab(
                  label: 'Notes',
                  count: data.notes.length,
                  selected: _activeSection == PillarSectionTab.notes,
                  accentColor: widget.pillar.accentColor,
                  onTap: () =>
                      setState(() => _activeSection = PillarSectionTab.notes),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: Colors.white.withValues(alpha: 0.07),
          ),

          // Quick-capture bar matching reference
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF14141B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _openFullEditor(context),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.pillar.accentColor,
                        boxShadow: [
                          BoxShadow(
                            color: widget.pillar.accentColor.withValues(
                              alpha: 0.45,
                            ),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        size: 19,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _quickAddController,
                      style: widget.pillar.bodyStyle(size: 14.5),
                      decoration: InputDecoration(
                        hintText: quickHint,
                        hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.42),
                          fontSize: 14.5,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _submitQuickAdd(),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.tune_rounded,
                      size: 19,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                    tooltip: 'Detailed editor',
                    onPressed: () => _openFullEditor(context),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: _submitQuickAdd,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.pillar.accentColor.withValues(alpha: 0.2),
                      ),
                      child: Icon(
                        Icons.arrow_upward_rounded,
                        size: 18,
                        color: widget.pillar.accentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: switch (_activeSection) {
              PillarSectionTab.tasks => TaskSection(
                  pillar: widget.pillar,
                  tasks: data.tasks,
                  searchQuery: widget.searchQuery,
                  onToggleComplete: (task) => widget.storage.updateTask(
                    widget.pillar.type,
                    task.copyWith(isCompleted: !task.isCompleted),
                  ),
                  onEdit: (task) async {
                    final updated = await showTaskEditorSheet(
                      context: context,
                      pillar: widget.pillar,
                      existing: task,
                    );
                    if (updated != null) {
                      await widget.storage.updateTask(
                        widget.pillar.type,
                        updated,
                      );
                    }
                  },
                  onDelete: (task) => widget.storage.deleteTask(
                    widget.pillar.type,
                    task.id,
                  ),
                ),
              PillarSectionTab.habits => HabitSection(
                  pillar: widget.pillar,
                  habits: data.habits,
                  searchQuery: widget.searchQuery,
                  onToggleDate: (habit, date) =>
                      widget.storage.toggleHabitDate(
                    widget.pillar.type,
                    habit.id,
                    date,
                  ),
                  onEdit: (habit) async {
                    final updated = await showHabitEditorSheet(
                      context: context,
                      pillar: widget.pillar,
                      existing: habit,
                    );
                    if (updated != null) {
                      await widget.storage.updateHabit(
                        widget.pillar.type,
                        updated,
                      );
                    }
                  },
                  onDelete: (habit) => widget.storage.deleteHabit(
                    widget.pillar.type,
                    habit.id,
                  ),
                ),
              PillarSectionTab.notes => NoteSection(
                  pillar: widget.pillar,
                  notes: data.notes,
                  searchQuery: widget.searchQuery,
                  onTogglePin: (note) => widget.storage.updateNote(
                    widget.pillar.type,
                    note.copyWith(isPinned: !note.isPinned),
                  ),
                  onEdit: (note) async {
                    final updated = await showNoteEditorSheet(
                      context: context,
                      pillar: widget.pillar,
                      existing: note,
                    );
                    if (updated != null) {
                      await widget.storage.updateNote(
                        widget.pillar.type,
                        updated,
                      );
                    }
                  },
                  onDelete: (note) => widget.storage.deleteNote(
                    widget.pillar.type,
                    note.id,
                  ),
                ),
            },
          ),
        ],
      ),
    );
  }
}

class _SectionTab extends StatelessWidget {
  const _SectionTab({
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? const Color(0xFFF5F5F7)
                        : Colors.white.withValues(alpha: 0.48),
                  ),
                ),
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? accentColor
                        : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? const Color(0xFF0A0A0D)
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 2.5,
            width: selected ? 62 : 0,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerWavePainter extends CustomPainter {
  const _BannerWavePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = color.withValues(alpha: 0.16);

    final center = Offset(size.width * 0.92, size.height * 0.12);
    for (final radius in [65.0, 100.0, 135.0, 170.0]) {
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BannerWavePainter oldDelegate) =>
      oldDelegate.color != color;
}
