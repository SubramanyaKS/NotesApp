import 'package:flutter/material.dart';
import 'package:notesapp/utils/note_sort_option.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.isArchiveView,
    required this.noteCount,
    required this.archivedCount,
    required this.isGridView,
    required this.isDarkMode,
    required this.activeSortOption,
    required this.onToggleArchiveView,
    required this.onToggleGridView,
    required this.onToggleTheme,
    required this.onSelectSort,
  });

  final bool isArchiveView;
  final int noteCount;
  final int archivedCount;
  final bool isGridView;
  final bool isDarkMode;
  final NoteSortOption? activeSortOption;
  final VoidCallback onToggleArchiveView;
  final VoidCallback onToggleGridView;
  final VoidCallback onToggleTheme;
  final ValueChanged<NoteSortOption> onSelectSort;

  String get _subtitle {
    if (isArchiveView) {
      if (noteCount == 0) return 'No archived notes';
      return noteCount == 1 ? '1 archived note' : '$noteCount archived notes';
    }
    if (noteCount == 0) return 'Capture your thoughts';
    return noteCount == 1 ? '1 note' : '$noteCount notes';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isArchiveView ? 'Archive' : 'Notes App',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _subtitle,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        HeaderActionButton(
          tooltip: isArchiveView ? 'Back to Notes' : 'View Archive',
          icon: isArchiveView ? Icons.notes_rounded : Icons.archive_outlined,
          highlighted: isArchiveView,
          showBadge: !isArchiveView && archivedCount > 0,
          onPressed: onToggleArchiveView,
        ),
        const SizedBox(width: 8),
        HeaderActionButton(
          tooltip: isGridView ? 'Switch to list view' : 'Switch to grid view',
          icon:
              isGridView ? Icons.view_agenda_outlined : Icons.grid_view_rounded,
          onPressed: onToggleGridView,
        ),
        const SizedBox(width: 8),
        HeaderActionButton(
          tooltip: isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
          icon: isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          onPressed: onToggleTheme,
        ),
        const SizedBox(width: 8),
        PopupMenuButton<NoteSortOption>(
          tooltip: 'Sort',
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          onSelected: onSelectSort,
          itemBuilder: (context) {
            return NoteSortOption.values.map((option) {
              final isSelected = activeSortOption == option;
              return PopupMenuItem<NoteSortOption>(
                value: option,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        option.label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isSelected
                              ? colorScheme.primary
                              : colorScheme.onSurface,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                    ],
                  ],
                ),
              );
            }).toList();
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
            child: Icon(
              Icons.sort_rounded,
              size: 20,
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class HeaderActionButton extends StatelessWidget {
  const HeaderActionButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.highlighted = false,
    this.showBadge = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool highlighted;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: highlighted
                    ? colorScheme.primaryContainer
                    : theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: highlighted
                      ? colorScheme.primary
                      : colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Icon(
                icon,
                size: 20,
                color: highlighted
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurface,
              ),
            ),
            if (showBadge)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
