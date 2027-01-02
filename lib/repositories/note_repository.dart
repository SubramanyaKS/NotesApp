import 'package:hive/hive.dart';
import 'package:notesapp/models/note.dart';

abstract interface class NoteRepository {
  List<Note> getAll();
  Note? getAt(int index);
  int get length;
  void add(Note note);
  void update(Note note);
  void delete(Note note);
  void deleteAt(int index);
}

class HiveNoteRepository implements NoteRepository {
  final Box<Note> _box;

  HiveNoteRepository(this._box);

  @override
  List<Note> getAll() => _box.values.toList();

  @override
  Note? getAt(int index) {
    if (index < 0 || index >= _box.length) return null;
    return _box.getAt(index);
  }

  @override
  int get length => _box.length;

  @override
  void add(Note note) {
    _box.add(note);
  }

  @override
  void update(Note note) {
    note.save();
  }

  @override
  void delete(Note note) {
    final key = note.key;
    if (key != null && _box.containsKey(key)) {
      _box.delete(key);
    }
  }

  @override
  void deleteAt(int index) {
    if (index < 0 || index >= _box.length) return;
    _box.deleteAt(index);
  }
}
