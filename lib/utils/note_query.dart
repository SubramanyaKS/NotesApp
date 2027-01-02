import 'package:notesapp/models/note.dart';
import 'package:notesapp/utils/note_sort_option.dart';

class NoteQuery {
  const NoteQuery({
    this.searchQuery = '',
    this.priority,
    this.tag,
    this.pinnedOnly = false,
    this.sortOption,
  });

  final String searchQuery;
  final String? priority;
  final String? tag;
  final bool pinnedOnly;
  final NoteSortOption? sortOption;

  bool get hasActiveFilter =>
      searchQuery.trim().isNotEmpty ||
      priority != null ||
      tag != null ||
      pinnedOnly;

  List<Note> apply(List<Note> source) {
    final query = searchQuery.trim().toLowerCase();
    final selectedTagLower = tag?.toLowerCase();

    final filtered = source.where((note) {
      if (pinnedOnly && !note.pinned) return false;
      if (priority != null && note.priority != priority) return false;
      if (selectedTagLower != null) {
        final hasTag =
            note.tags.any((t) => t.toLowerCase() == selectedTagLower);
        if (!hasTag) return false;
      }
      if (query.isNotEmpty) {
        final matchesTitle = note.title.toLowerCase().contains(query);
        final matchesBody = note.body.toLowerCase().contains(query);
        final matchesTag =
            note.tags.any((t) => t.toLowerCase().contains(query));
        if (!matchesTitle && !matchesBody && !matchesTag) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (a.pinned != b.pinned) {
        return a.pinned ? -1 : 1;
      }
      return sortOption?.compare(a, b) ?? 0;
    });

    return filtered;
  }

  static List<String> extractUniqueTags(List<Note> notes) {
    final seen = <String, String>{};
    for (final note in notes) {
      for (final tag in note.tags) {
        final trimmed = tag.trim();
        if (trimmed.isNotEmpty) {
          seen.putIfAbsent(trimmed.toLowerCase(), () => trimmed);
        }
      }
    }
    final tags = seen.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return tags;
  }
}
