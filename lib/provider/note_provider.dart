import 'package:flutter/material.dart';
import 'package:notesapp/models/note.dart';
import 'package:notesapp/repositories/note_repository.dart';
import 'package:notesapp/repositories/settings_repository.dart';
import 'package:notesapp/utils/note_query.dart';
import 'package:notesapp/utils/note_sort_option.dart';

class NoteProvider extends ChangeNotifier {
  static const String _sortFieldKey = 'sortField';
  static const String _sortAscendingKey = 'sortAscending';
  static const String _isGridViewKey = 'isGridView';

  final NoteRepository _noteRepository;
  final SettingsRepository? _settingsRepository;

  String _searchQuery = '';
  NoteSortOption? _sortOption;
  String? _selectedPriority;
  String? _selectedTag;
  bool _pinnedOnly = false;
  bool _isGridView = false;
  bool _showArchived = false;

  NoteProvider({
    required NoteRepository noteRepository,
    SettingsRepository? settingsRepository,
  })  : _noteRepository = noteRepository,
        _settingsRepository = settingsRepository {
    _loadPreferences();
  }

  void _loadPreferences() {
    final field = _settingsRepository?.get<String>(_sortFieldKey);
    final ascending = _settingsRepository?.get<bool>(_sortAscendingKey) ?? true;
    _sortOption = NoteSortOption.fromField(field, ascending);
    _isGridView = _settingsRepository?.get<bool>(_isGridViewKey) ?? false;
  }

  String get searchQuery => _searchQuery;
  NoteSortOption? get sortOption => _sortOption;
  String? get sortField => _sortOption?.field;
  bool get sortAscending => _sortOption?.ascending ?? true;
  String? get selectedPriority => _selectedPriority;
  String? get selectedTag => _selectedTag;
  bool get pinnedOnly => _pinnedOnly;
  bool get isGridView => _isGridView;
  bool get showArchived => _showArchived;

  NoteQuery get _currentQuery => NoteQuery(
        searchQuery: _searchQuery,
        priority: _selectedPriority,
        tag: _selectedTag,
        pinnedOnly: _pinnedOnly,
        sortOption: _sortOption,
      );

  bool get hasActiveFilter => _currentQuery.hasActiveFilter;

  List<Note> get allNotes => _noteRepository.getAll();
  List<Note> get activeNotes => allNotes.where((n) => !n.archived).toList();
  List<Note> get archivedNotes => allNotes.where((n) => n.archived).toList();
  int get activeCount => activeNotes.length;
  int get archivedCount => archivedNotes.length;

  List<Note> get _scopedNotes => _showArchived ? archivedNotes : activeNotes;

  List<String> get allTags => NoteQuery.extractUniqueTags(_scopedNotes);

  List<Note> get filteredNotes => _currentQuery.apply(_scopedNotes);

  void toggleGridView() {
    _isGridView = !_isGridView;
    _settingsRepository?.put(_isGridViewKey, _isGridView);
    notifyListeners();
  }

  void toggleShowArchived() {
    _showArchived = !_showArchived;
    _selectedPriority = null;
    _selectedTag = null;
    _pinnedOnly = false;
    notifyListeners();
  }

  void setShowArchived(bool value) {
    if (_showArchived == value) return;
    _showArchived = value;
    _selectedPriority = null;
    _selectedTag = null;
    _pinnedOnly = false;
    notifyListeners();
  }

  void archiveNote(Note note) {
    note.archived = true;
    note.pinned = false;
    _noteRepository.update(note);
    notifyListeners();
  }

  void unarchiveNote(Note note) {
    note.archived = false;
    _noteRepository.update(note);
    notifyListeners();
  }

  void toggleArchive(Note note) {
    if (note.archived) {
      unarchiveNote(note);
    } else {
      archiveNote(note);
    }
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

  void setTagFilter(String? tag) {
    _selectedTag = tag;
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
    _selectedTag = null;
    _pinnedOnly = false;
    notifyListeners();
  }

  void addNote(Note note) {
    debugPrint("Adding note: ${note.title}");
    _noteRepository.add(note);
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
      updatedAt: note.updatedAt,
      tags: note.tags,
      archived: note.archived,
    );
    _noteRepository.add(restored);
    notifyListeners();
  }

  void updateNote(
    int index,
    String title,
    String body,
    String priority, {
    List<String>? tags,
  }) {
    final note = _noteRepository.getAt(index);
    if (note == null) return;
    note.title = title;
    note.body = body;
    note.priority = priority;
    if (tags != null) {
      note.tags = List<String>.from(tags);
    }
    note.updatedAt = DateTime.now();
    _noteRepository.update(note);
    notifyListeners();
  }

  void updateNoteByNote(
    Note note,
    String title,
    String body,
    String priority, {
    List<String>? tags,
  }) {
    note.title = title;
    note.body = body;
    note.priority = priority;
    if (tags != null) {
      note.tags = List<String>.from(tags);
    }
    note.updatedAt = DateTime.now();
    _noteRepository.update(note);
    notifyListeners();
  }

  void removeNoteAt(int index) {
    _noteRepository.deleteAt(index);
    notifyListeners();
  }

  void removeNote(Note note) {
    _noteRepository.delete(note);
    notifyListeners();
  }

  void pinNote(Note note) {
    note.pinned = !note.pinned;
    _noteRepository.update(note);
    notifyListeners();
  }

  void setSortOption(NoteSortOption option) {
    _sortOption = option;
    _settingsRepository?.put(_sortFieldKey, option.field);
    _settingsRepository?.put(_sortAscendingKey, option.ascending);
    notifyListeners();
  }

  void sortNotes(String field, bool ascending) {
    final option = NoteSortOption.fromField(field, ascending);
    if (option == null) return;
    setSortOption(option);
  }
}
