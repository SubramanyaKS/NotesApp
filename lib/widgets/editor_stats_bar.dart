import 'package:flutter/material.dart';

class EditorStatsBar extends StatelessWidget {
  const EditorStatsBar({
    super.key,
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final trimmed = text.trim();
    final words = trimmed.isEmpty ? 0 : trimmed.split(RegExp(r'\s+')).length;
    final chars = text.length;

    final wordLabel = words == 1 ? '1 word' : '$words words';
    final charLabel = chars == 1 ? '1 char' : '$chars chars';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Text(
        '$wordLabel • $charLabel',
        style: theme.textTheme.labelMedium,
      ),
    );
  }
}
