import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:notesapp/models/note.dart';

class NoteProvider extends ChangeNotifier {
  final Box<Note> _noteBox;
  String _searchQuery = '';
  String? _sortField;
  bool _sortAscending = true;
  String? _selectedPriority;
  bool _pinnedOnly = false;

  NoteProvider({Box<Note>? noteBox})
      : _noteBox = noteBox ?? Hive.box<Note>('notes');

  String get searchQuery => _searchQuery;
  String? get sortField => _sortField;
  bool get sortAscending => _sortAscending;
  String? get selectedPriority => _selectedPriority;
  bool get pinnedOnly => _pinnedOnly;
  bool get hasActiveFilter =>
      _searchQuery.trim().isNotEmpty ||
      _selectedPriority != null ||
      _pinnedOnly;

  List<Note> get allNotes => _noteBox.values.toList();

  List<Note> get filteredNotes {
    final query = _searchQuery.trim().toLowerCase();
    final List<Note> notes = allNotes.where((note) {
      if (_pinnedOnly && !note.pinned) {
        return false;
      }
      if (_selectedPriority != null && note.priority != _selectedPriority) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchesTitle = note.title.toLowerCase().contains(query);
        final matchesBody = note.body.toLowerCase().contains(query);
        if (!matchesTitle && !matchesBody) {
          return false;
        }
      }
      return true;
    }).toList();

    notes.sort((a, b) {
      if (a.pinned != b.pinned) {
        return a.pinned ? -1 : 1;
      }

      if (_sortField == null) {
        return 0;
      }

      switch (_sortField) {
        case 'title':
          final cmp = a.title.toLowerCase().compareTo(b.title.toLowerCase());
          return _sortAscending ? cmp : -cmp;
        case 'index':
          final cmp = a.id.compareTo(b.id);
          return _sortAscending ? cmp : -cmp;
        default:
          return 0;
      }
    });

    return notes;
  }

  void searchNotes(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setPriorityFilter(String? priority) {
    _selectedPriority = priority;
    _pinnedOnly = false;
    notifyListeners();
  }

  void togglePinnedOnly() {
    _pinnedOnly = !_pinnedOnly;
    if (_pinnedOnly) {
      _selectedPriority = null;
    }
    notifyListeners();
  }

  void clearFilters() {
    _selectedPriority = null;
    _pinnedOnly = false;
    notifyListeners();
  }

  void addNote(Note note) {
    debugPrint("Adding note: ${note.title}");
    _noteBox.add(note);
    notifyListeners();
    debugPrint("Note added successfully, total notes: ${allNotes.length}");
  }

  void restoreNote(Note note) {
    final restored = Note(
      id: note.id,
      title: note.title,
      body: note.body,
      created: note.created,
      priority: note.priority,
      pinned: note.pinned,
    );
    _noteBox.add(restored);
    notifyListeners();
  }

  void updateNote(int index, String title, String body, String priority) {
    if (index < 0 || index >= _noteBox.length) return;
    final note = _noteBox.getAt(index);
    if (note == null) return;
    note.title = title;
    note.body = body;
    note.priority = priority;
    note.save();
    notifyListeners();
  }

  void updateNoteByNote(Note note, String title, String body, String priority) {
    note.title = title;
    note.body = body;
    note.priority = priority;
    note.save();
    notifyListeners();
  }

  void removeNoteAt(int index) {
    if (index < 0 || index >= _noteBox.length) return;
    _noteBox.deleteAt(index);
    notifyListeners();
  }

  void removeNote(Note note) {
    final key = note.key;
    if (key != null && _noteBox.containsKey(key)) {
      _noteBox.delete(key);
      notifyListeners();
    }
  }

  void pinNote(Note note) {
    note.pinned = !note.pinned;
    note.save();
    notifyListeners();
  }

  void sortNotes(String field, bool ascending) {
    _sortField = field;
    _sortAscending = ascending;
    notifyListeners();
  }
}
