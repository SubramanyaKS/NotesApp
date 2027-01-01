import 'package:flutter/material.dart';
import 'package:notesapp/utils/priority.dart';
import 'package:notesapp/utils/utils.dart';

class PrioritySelector extends StatelessWidget {
  const PrioritySelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  final Priority? selected;
  final ValueChanged<Priority> onChanged;
  final bool enabled;

  static const List<Priority> _orderedPriorities = [
    Priority.low,
    Priority.medium,
    Priority.high,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.72,
        child: Row(
          children: _orderedPriorities.asMap().entries.map((entry) {
            final index = entry.key;
            final priority = entry.value;
            final style = getPriorityStyle(
              priority.name,
              brightness: theme.brightness,
            );
            final isSelected = selected == priority;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index < _orderedPriorities.length - 1 ? 10 : 0,
                ),
                child: InkWell(
                  onTap: () => onChanged(priority),
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? style.background : theme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? style.accent
                            : colorScheme.outlineVariant.withValues(alpha: 0.7),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: style.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            style.label,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: isSelected
                                  ? style.accent
                                  : colorScheme.onSurfaceVariant,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
