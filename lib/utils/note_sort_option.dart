import 'package:notesapp/models/note.dart';

enum NoteSortOption {
  updatedDesc(
    field: 'updated',
    ascending: false,
    label: 'Sort by Recently Updated',
  ),
  titleAsc(
    field: 'title',
    ascending: true,
    label: 'Sort by Title (A–Z)',
  ),
  titleDesc(
    field: 'title',
    ascending: false,
    label: 'Sort by Title (Z–A)',
  ),
  createdAsc(
    field: 'index',
    ascending: true,
    label: 'Sort by Oldest First',
  ),
  createdDesc(
    field: 'index',
    ascending: false,
    label: 'Sort by Newest First',
  );

  const NoteSortOption({
    required this.field,
    required this.ascending,
    required this.label,
  });

  final String field;
  final bool ascending;
  final String label;

  int compare(Note a, Note b) {
    final int cmp;
    switch (field) {
      case 'updated':
        cmp = a.lastModified.compareTo(b.lastModified);
        break;
      case 'title':
        cmp = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        break;
      case 'index':
        cmp = a.id.compareTo(b.id);
        break;
      default:
        cmp = 0;
    }
    return ascending ? cmp : -cmp;
  }

  static NoteSortOption? fromField(String? field, bool ascending) {
    if (field == null) return null;
    for (final option in NoteSortOption.values) {
      if (option.field == field && option.ascending == ascending) {
        return option;
      }
    }
    return null;
  }
}
