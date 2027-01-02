import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:notesapp/models/note.dart';
import 'package:notesapp/provider/note_provider.dart';
import 'package:notesapp/repositories/note_repository.dart';
import 'package:notesapp/repositories/settings_repository.dart';
import 'package:notesapp/utils/note_sort_option.dart';

void main() {
  late Directory tempDir;
  late Box<Note> noteBox;
  late NoteProvider noteProvider;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('notesapp_unit_test_');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(NoteAdapter().typeId)) {
      Hive.registerAdapter(NoteAdapter());
    }
    noteBox = await Hive.openBox<Note>('notes');
    noteProvider = NoteProvider(noteRepository: HiveNoteRepository(noteBox));
  });

  tearDown(() async {
    await noteBox.clear();
    await noteBox.close();
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Note createNote({
    required int id,
    required String title,
    String body = 'Body content',
    String priority = 'low',
    bool pinned = false,
  }) {
    return Note(
      id: id,
      title: title,
      body: body,
      created: DateTime(2025, 1, 1),
      priority: priority,
      pinned: pinned,
    );
  }

  test('Add a note', () {
    final note = createNote(id: 1, title: 'Test Note', body: 'This is a test');

    noteProvider.addNote(note);

    expect(noteProvider.allNotes.length, 1);
    expect(noteProvider.allNotes.first.title, 'Test Note');
  });

  test('Remove a note by index and by Note object', () {
    final note1 = createNote(id: 1, title: 'Note 1');
    final note2 = createNote(id: 2, title: 'Note 2');
    noteProvider.addNote(note1);
    noteProvider.addNote(note2);

    noteProvider.removeNote(note1);
    expect(noteProvider.allNotes.length, 1);
    expect(noteProvider.allNotes.first.title, 'Note 2');

    noteProvider.removeNoteAt(0);
    expect(noteProvider.allNotes, isEmpty);
  });

  test('Update a note by index and by Note object', () {
    final note = createNote(id: 1, title: 'Initial', body: 'Initial body');
    noteProvider.addNote(note);

    noteProvider.updateNote(0, 'Updated Title', 'Updated Body', 'high');
    expect(noteProvider.allNotes.first.title, 'Updated Title');
    expect(noteProvider.allNotes.first.body, 'Updated Body');
    expect(noteProvider.allNotes.first.priority, 'high');

    noteProvider.updateNoteByNote(
      noteProvider.allNotes.first,
      'Second Update',
      'Second Body',
      'medium',
    );
    expect(noteProvider.allNotes.first.title, 'Second Update');
    expect(noteProvider.allNotes.first.body, 'Second Body');
    expect(noteProvider.allNotes.first.priority, 'medium');
  });

  test('Search returns matching notes and empty list when no matches exist',
      () {
    noteProvider.addNote(
        createNote(id: 1, title: 'Grocery List', body: 'Milk and eggs'));
    noteProvider.addNote(
        createNote(id: 2, title: 'Work Tasks', body: 'Finish Flutter refactor'));

    noteProvider.searchNotes('grocery');
    expect(noteProvider.filteredNotes.length, 1);
    expect(noteProvider.filteredNotes.first.title, 'Grocery List');

    noteProvider.searchNotes('nonexistent-term');
    expect(noteProvider.filteredNotes, isEmpty);

    noteProvider.searchNotes('');
    expect(noteProvider.filteredNotes.length, 2);
  });

  test('Sort notes by title is case-insensitive and keeps pinned notes first',
      () {
    noteProvider.addNote(createNote(id: 1, title: 'banana', pinned: false));
    noteProvider.addNote(createNote(id: 2, title: 'Apple', pinned: false));
    noteProvider.addNote(createNote(id: 3, title: 'zebra', pinned: true));

    noteProvider.sortNotes('title', true);
    expect(
      noteProvider.filteredNotes.map((n) => n.title).toList(),
      ['zebra', 'Apple', 'banana'],
    );

    noteProvider.sortNotes('title', false);
    expect(
      noteProvider.filteredNotes.map((n) => n.title).toList(),
      ['zebra', 'banana', 'Apple'],
    );
  });

  test('Sort notes by index ascending and descending', () {
    noteProvider.addNote(createNote(id: 30, title: 'Third'));
    noteProvider.addNote(createNote(id: 10, title: 'First'));
    noteProvider.addNote(createNote(id: 20, title: 'Second'));

    noteProvider.sortNotes('index', true);
    expect(noteProvider.filteredNotes.map((n) => n.id).toList(), [10, 20, 30]);

    noteProvider.sortNotes('index', false);
    expect(noteProvider.filteredNotes.map((n) => n.id).toList(), [30, 20, 10]);
  });

  test('Pinning moves note to top and preserves active search and sort', () {
    final note1 = createNote(id: 1, title: 'Flutter Basics');
    final note2 = createNote(id: 2, title: 'Flutter Advanced');
    final note3 = createNote(id: 3, title: 'Cooking');

    noteProvider.addNote(note1);
    noteProvider.addNote(note2);
    noteProvider.addNote(note3);

    noteProvider.searchNotes('flutter');
    noteProvider.sortNotes('title', true);
    expect(
      noteProvider.filteredNotes.map((n) => n.title).toList(),
      ['Flutter Advanced', 'Flutter Basics'],
    );

    noteProvider.pinNote(note1);
    expect(note1.pinned, isTrue);
    expect(
      noteProvider.filteredNotes.map((n) => n.title).toList(),
      ['Flutter Basics', 'Flutter Advanced'],
    );
  });

  test('Priority and pinned filters work and clear properly', () {
    noteProvider.addNote(
        createNote(id: 1, title: 'Urgent', priority: 'high', pinned: true));
    noteProvider.addNote(
        createNote(id: 2, title: 'Normal', priority: 'medium', pinned: false));
    noteProvider.addNote(
        createNote(id: 3, title: 'Later', priority: 'low', pinned: false));

    noteProvider.setPriorityFilter('high');
    expect(noteProvider.filteredNotes.map((n) => n.title).toList(), ['Urgent']);

    noteProvider.togglePinnedOnly();
    expect(noteProvider.filteredNotes.map((n) => n.title).toList(), ['Urgent']);

    noteProvider.clearFilters();
    expect(noteProvider.filteredNotes.length, 3);
  });

  test('restoreNote re-adds a deleted note copy', () {
    final note = createNote(id: 42, title: 'Restore Me', priority: 'high');
    noteProvider.addNote(note);
    noteProvider.removeNote(note);
    expect(noteProvider.allNotes, isEmpty);

    noteProvider.restoreNote(note);
    expect(noteProvider.allNotes.length, 1);
    expect(noteProvider.allNotes.first.title, 'Restore Me');
    expect(noteProvider.allNotes.first.priority, 'high');
  });

  test('Persists grid view and sort preferences in settings box', () async {
    final settingsBox = await Hive.openBox('settings_unit_test');
    addTearDown(() async {
      if (settingsBox.isOpen) {
        await settingsBox.close();
      }
    });

    final provider1 = NoteProvider(
      noteRepository: HiveNoteRepository(noteBox),
      settingsRepository: HiveSettingsRepository(settingsBox),
    );
    expect(provider1.isGridView, isFalse);
    expect(provider1.sortOption, isNull);

    provider1.toggleGridView();
    provider1.sortNotes('title', false);

    final provider2 = NoteProvider(
      noteRepository: HiveNoteRepository(noteBox),
      settingsRepository: HiveSettingsRepository(settingsBox),
    );
    expect(provider2.isGridView, isTrue);
    expect(provider2.sortOption, NoteSortOption.titleDesc);
  });

  test('Updates updatedAt timestamp and sorts by Recently Updated', () {
    final older = Note(
      id: 1,
      title: 'Older Note',
      body: 'Body 1',
      created: DateTime(2025, 1, 1),
      priority: 'low',
      pinned: false,
    );
    final newer = Note(
      id: 2,
      title: 'Newer Note',
      body: 'Body 2',
      created: DateTime(2025, 2, 1),
      priority: 'low',
      pinned: false,
    );

    noteProvider.addNote(older);
    noteProvider.addNote(newer);

    expect(older.updatedAt, isNull);
    noteProvider.updateNoteByNote(older, 'Older Note Edited', 'Body 1', 'low');
    expect(older.updatedAt, isNotNull);

    noteProvider.sortNotes('updated', false);
    expect(
      noteProvider.filteredNotes.map((n) => n.title).toList(),
      ['Older Note Edited', 'Newer Note'],
    );
  });

  test('Collects allTags, filters by tag, and searches by tag', () {
    noteProvider.addNote(Note(
      id: 1,
      title: 'Sprint Plan',
      body: 'Tasks for Q1',
      created: DateTime(2025, 1, 1),
      priority: 'high',
      pinned: false,
      tags: ['Work', 'Planning'],
    ));
    noteProvider.addNote(Note(
      id: 2,
      title: 'Groceries',
      body: 'Apples and bread',
      created: DateTime(2025, 1, 2),
      priority: 'low',
      pinned: false,
      tags: ['Personal', 'Shopping'],
    ));

    expect(noteProvider.allTags, ['Personal', 'Planning', 'Shopping', 'Work']);

    noteProvider.setTagFilter('work');
    expect(
      noteProvider.filteredNotes.map((n) => n.title).toList(),
      ['Sprint Plan'],
    );

    noteProvider.clearFilters();
    noteProvider.searchNotes('shopping');
    expect(
      noteProvider.filteredNotes.map((n) => n.title).toList(),
      ['Groceries'],
    );
  });

  test('Archives and unarchives notes with separate active and archive views',
      () {
    final note1 = createNote(id: 1, title: 'Active Note', pinned: true);
    final note2 = createNote(id: 2, title: 'Old Note');
    noteProvider.addNote(note1);
    noteProvider.addNote(note2);

    noteProvider.archiveNote(note1);
    expect(note1.archived, isTrue);
    expect(note1.pinned, isFalse);
    expect(noteProvider.activeCount, 1);
    expect(noteProvider.archivedCount, 1);
    expect(
      noteProvider.filteredNotes.map((n) => n.title).toList(),
      ['Old Note'],
    );

    noteProvider.toggleShowArchived();
    expect(noteProvider.showArchived, isTrue);
    expect(
      noteProvider.filteredNotes.map((n) => n.title).toList(),
      ['Active Note'],
    );

    noteProvider.unarchiveNote(note1);
    expect(noteProvider.archivedCount, 0);
    expect(noteProvider.activeCount, 2);
  });
}
