import 'package:material_ui/material_ui.dart';

import '../../models/pillar.dart';
import '../../models/pillar_items.dart';
import 'confirm_delete_dialog.dart';

class NoteSection extends StatelessWidget {
  const NoteSection({
    super.key,
    required this.pillar,
    required this.notes,
    required this.searchQuery,
    required this.onTogglePin,
    required this.onEdit,
    required this.onDelete,
  });

  final PillarConfig pillar;
  final List<NoteItem> notes;
  final String searchQuery;
  final ValueChanged<NoteItem> onTogglePin;
  final ValueChanged<NoteItem> onEdit;
  final ValueChanged<NoteItem> onDelete;

  Future<void> _confirmAndDelete(BuildContext context, NoteItem note) async {
    final confirmed = await showDeleteConfirmation(
      context: context,
      itemType: 'Note',
      itemTitle: note.title,
      accentColor: pillar.accentColor,
    );
    if (confirmed) {
      onDelete(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = searchQuery.trim().toLowerCase();
    final filtered = notes.where((n) {
      if (query.isEmpty) return true;
      return n.title.toLowerCase().contains(query) ||
          n.content.toLowerCase().contains(query) ||
          n.tags.any((t) => t.toLowerCase().contains(query));
    }).toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          query.isNotEmpty ? 'No matching notes' : 'No notes yet',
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
        final note = filtered[index];
        return _NoteCard(
          pillar: pillar,
          note: note,
          onTogglePin: () => onTogglePin(note),
          onEdit: () => onEdit(note),
          onDelete: () => _confirmAndDelete(context, note),
        );
      },
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.pillar,
    required this.note,
    required this.onTogglePin,
    required this.onEdit,
    required this.onDelete,
  });

  final PillarConfig pillar;
  final NoteItem note;
  final VoidCallback onTogglePin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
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
                  if (note.isPinned)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.push_pin_rounded,
                        size: 14,
                        color: pillar.accentColor,
                      ),
                    ),
                  Expanded(
                    child: Text(
                      note.title,
                      style: pillar.bodyStyle(
                        size: 15,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      note.isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      size: 16,
                      color: note.isPinned
                          ? pillar.accentColor
                          : Colors.white.withValues(alpha: 0.3),
                    ),
                    onPressed: onTogglePin,
                    tooltip: note.isPinned ? 'Unpin' : 'Pin note',
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    onPressed: onDelete,
                    tooltip: 'Delete note',
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              if (note.content.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  note.content,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: pillar.bodyStyle(
                    size: 13.5,
                    color: Colors.white.withValues(alpha: 0.65),
                    height: 1.45,
                  ),
                ),
              ],
              if (note.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: note.tags.map((tag) {
                    return Text(
                      '#$tag',
                      style: TextStyle(
                        fontSize: 12,
                        color: pillar.accentColor.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Future<NoteItem?> showNoteEditorSheet({
  required BuildContext context,
  required PillarConfig pillar,
  NoteItem? existing,
}) {
  final titleController = TextEditingController(text: existing?.title ?? '');
  final contentController = TextEditingController(
    text: existing?.content ?? '',
  );
  final tagsController = TextEditingController(
    text: existing?.tags.join(', ') ?? '',
  );
  var isPinned = existing?.isPinned ?? false;

  return showModalBottomSheet<NoteItem>(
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        existing == null ? 'New Note' : 'Edit Note',
                        style: pillar.bodyStyle(
                          size: 17,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isPinned
                            ? Icons.push_pin_rounded
                            : Icons.push_pin_outlined,
                        color: isPinned ? pillar.accentColor : Colors.white54,
                      ),
                      onPressed: () =>
                          setModalState(() => isPinned = !isPinned),
                      tooltip: 'Pin note',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleController,
                  autofocus: true,
                  style: pillar.bodyStyle(size: 15),
                  decoration: const InputDecoration(
                    hintText: 'Note title',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: contentController,
                  maxLines: 5,
                  style: pillar.bodyStyle(size: 14),
                  decoration: const InputDecoration(
                    hintText: 'Write your thoughts...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tagsController,
                  style: pillar.bodyStyle(size: 14),
                  decoration: const InputDecoration(
                    hintText: 'Tags (comma separated)',
                  ),
                ),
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
                    final tags = tagsController.text
                        .split(',')
                        .map((e) => e.trim())
                        .where((e) => e.isNotEmpty)
                        .toList();
                    final result = (existing ??
                            NoteItem(
                              id: 'n_${DateTime.now().microsecondsSinceEpoch}',
                              title: title,
                              updatedAt: DateTime.now(),
                            ))
                        .copyWith(
                      title: title,
                      content: contentController.text.trim(),
                      tags: tags,
                      isPinned: isPinned,
                      updatedAt: DateTime.now(),
                    );
                    Navigator.of(ctx).pop(result);
                  },
                  child: Text(
                    existing == null ? 'Save Note' : 'Save',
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
