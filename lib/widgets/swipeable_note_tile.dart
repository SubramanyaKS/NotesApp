import 'package:flutter/material.dart';
import 'package:notesapp/models/note.dart';
import 'package:notesapp/widgets/note_card.dart';

class SwipeableNoteTile extends StatelessWidget {
  const SwipeableNoteTile({
    super.key,
    required this.note,
    required this.index,
    required this.isArchiveView,
    required this.onTap,
    required this.onLongPress,
    required this.onSwipeArchive,
    required this.onSwipeDelete,
    required this.onArchiveToggle,
    required this.onDelete,
  });

  final Note note;
  final int index;
  final bool isArchiveView;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback onSwipeArchive;
  final VoidCallback onSwipeDelete;
  final VoidCallback onArchiveToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 260 + (index.clamp(0, 6) * 45)),
      builder: (context, animValue, child) {
        return Opacity(
          opacity: animValue,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - animValue)),
            child: child,
          ),
        );
      },
      child: Dismissible(
        key: ValueKey(
            'note_${note.key ?? note.id}_${isArchiveView ? 'arch' : 'act'}'),
        direction: DismissDirection.horizontal,
        background: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          decoration: BoxDecoration(
            color: isArchiveView
                ? const Color(0xFF2E7D32)
                : const Color(0xFF00897B),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isArchiveView
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                isArchiveView ? 'Unarchive' : 'Archive',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        secondaryBackground: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: colorScheme.error,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.delete_outline_rounded,
                color: colorScheme.onError,
              ),
              const SizedBox(width: 6),
              Text(
                'Delete',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onError,
                ),
              ),
            ],
          ),
        ),
        onDismissed: (direction) {
          if (direction == DismissDirection.startToEnd) {
            onSwipeArchive();
          } else {
            onSwipeDelete();
          }
        },
        child: GestureDetector(
          onLongPress: onLongPress,
          onTap: onTap,
          child: NoteCard(
            note: note,
            onArchiveToggle: onArchiveToggle,
            onDelete: onDelete,
          ),
        ),
      ),
    );
  }
}
