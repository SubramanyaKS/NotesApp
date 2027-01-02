import 'package:flutter/material.dart';
import 'package:notesapp/utils/priority.dart';
import 'package:notesapp/utils/utils.dart';

class NoteFilterBar extends StatelessWidget {
  const NoteFilterBar({
    super.key,
    required this.showArchived,
    required this.pinnedOnly,
    required this.selectedPriority,
    required this.selectedTag,
    required this.tags,
    required this.onClearFilters,
    required this.onTogglePinnedOnly,
    required this.onSelectPriority,
    required this.onSelectTag,
  });

  final bool showArchived;
  final bool pinnedOnly;
  final String? selectedPriority;
  final String? selectedTag;
  final List<String> tags;
  final VoidCallback onClearFilters;
  final VoidCallback onTogglePinnedOnly;
  final ValueChanged<String?> onSelectPriority;
  final ValueChanged<String?> onSelectTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChipButton(
                label: 'All',
                selected:
                    selectedPriority == null && selectedTag == null && !pinnedOnly,
                onTap: onClearFilters,
              ),
              if (!showArchived) ...[
                const SizedBox(width: 8),
                FilterChipButton(
                  label: 'Pinned',
                  icon: Icons.push_pin_rounded,
                  selected: pinnedOnly,
                  onTap: onTogglePinnedOnly,
                ),
              ],
              const SizedBox(width: 8),
              for (final priority in const [
                Priority.high,
                Priority.medium,
                Priority.low,
              ]) ...[
                FilterChipButton(
                  label: getPriorityStyle(
                    priority.name,
                    brightness: theme.brightness,
                  ).label,
                  dotColor: getPriorityStyle(
                    priority.name,
                    brightness: theme.brightness,
                  ).accent,
                  selected: selectedPriority == priority.name,
                  onTap: () => onSelectPriority(
                    selectedPriority == priority.name ? null : priority.name,
                  ),
                ),
                if (priority != Priority.low) const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: tags.asMap().entries.map((entry) {
                final idx = entry.key;
                final tag = entry.value;
                final isSelected =
                    selectedTag?.toLowerCase() == tag.toLowerCase();
                return Padding(
                  padding: EdgeInsets.only(
                    right: idx < tags.length - 1 ? 8 : 0,
                  ),
                  child: FilterChipButton(
                    label: '#$tag',
                    selected: isSelected,
                    onTap: () => onSelectTag(isSelected ? null : tag),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}

class FilterChipButton extends StatelessWidget {
  const FilterChipButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primaryContainer : theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? colorScheme.primary
                : colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
            ],
            if (dotColor != null) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: selected
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
