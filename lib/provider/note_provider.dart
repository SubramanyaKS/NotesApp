import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:notesapp/models/note.dart';

class NoteProvider extends ChangeNotifier {
  static const String _sortFieldKey = 'sortField';
  static const String _sortAscendingKey = 'sortAscending';
  static const String _isGridViewKey = 'isGridView';

  final Box<Note> _noteBox;
  final Box? _settingsBox;
  String _searchQuery = '';
  String? _sortField;
  bool _sortAscending = true;
  String? _selectedPriority;
  bool _pinnedOnly = false;
  bool _isGridView = false;

  NoteProvider({Box<Note>? noteBox, Box? settingsBox})
      : _noteBox = noteBox ?? Hive.box<Note>('notes'),
        _settingsBox = settingsBox ??
            (Hive.isBoxOpen('settings') ? Hive.box('settings') : null) {
    _loadPreferences();
  }

  void _loadPreferences() {
    _sortField = _settingsBox?.get(_sortFieldKey) as String?;
    _sortAscending = (_settingsBox?.get(_sortAscendingKey) as bool?) ?? true;
    _isGridView = (_settingsBox?.get(_isGridViewKey) as bool?) ?? false;
  }

  String get searchQuery => _searchQuery;
  String? get sortField => _sortField;
  bool get sortAscending => _sortAscending;
  String? get selectedPriority => _selectedPriority;
  bool get pinnedOnly => _pinnedOnly;
  bool get isGridView => _isGridView;
  bool get hasActiveFilter =>
      _searchQuery.trim().isNotEmpty ||
      _selectedPriority != null ||
      _pinnedOnly;

  String? get activeSortKey {
    if (_sortField == 'title') {
      return _sortAscending ? 'Title Asc' : 'Title Desc';
    }
    if (_sortField == 'index') {
      return _sortAscending ? 'Index Asc' : 'Index Desc';
    }
    return null;
  }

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

  void toggleGridView() {
    _isGridView = !_isGridView;
    _settingsBox?.put(_isGridViewKey, _isGridView);
    notifyListeners();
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
    _settingsBox?.put(_sortFieldKey, field);
    _settingsBox?.put(_sortAscendingKey, ascending);
    notifyListeners();
  }
}
