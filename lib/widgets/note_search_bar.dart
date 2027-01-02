import 'package:flutter/material.dart';

class NoteSearchBar extends StatelessWidget {
  const NoteSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isFocused,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isFocused;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isFocused
              ? colorScheme.primary
              : colorScheme.outlineVariant.withValues(alpha: 0.6),
          width: isFocused ? 1.5 : 1,
        ),
        color: theme.cardColor,
      ),
      child: SearchBar(
        focusNode: focusNode,
        controller: controller,
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        constraints: const BoxConstraints(minHeight: 48),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 14),
        ),
        leading: Icon(
          Icons.search_rounded,
          size: 20,
          color: isFocused ? colorScheme.primary : colorScheme.onSurfaceVariant,
        ),
        trailing: hasQuery
            ? [
                IconButton(
                  tooltip: 'Clear search',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: onClear,
                ),
              ]
            : null,
        hintText: 'Search notes...',
        hintStyle: WidgetStatePropertyAll(theme.textTheme.bodyMedium),
        textStyle: WidgetStatePropertyAll(
          theme.textTheme.bodyLarge?.copyWith(height: 1.2),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
