import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:notesapp/models/note.dart';
import 'package:notesapp/provider/note_provider.dart';
import 'package:notesapp/provider/theme_provider.dart';
import 'package:notesapp/repositories/note_repository.dart';
import 'package:notesapp/repositories/settings_repository.dart';
import 'package:notesapp/screen/homescreen.dart';
import 'package:notesapp/utils/theme.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(NoteAdapter().typeId)) {
      Hive.registerAdapter(NoteAdapter());
    }
    if (!Hive.isBoxOpen('notes')) {
      await Hive.openBox<Note>('notes');
    }
    if (!Hive.isBoxOpen('settings')) {
      await Hive.openBox('settings');
    }
    debugPrint('Hive initialized successfully');
  } catch (e) {
    debugPrint('Hive initialization error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final Box<Note>? noteBox;
  final Box? settingsBox;
  final NoteRepository? noteRepository;
  final SettingsRepository? settingsRepository;

  const MyApp({
    super.key,
    this.noteBox,
    this.settingsBox,
    this.noteRepository,
    this.settingsRepository,
  });

  NoteRepository _resolveNoteRepository() {
    if (noteRepository != null) return noteRepository!;
    return HiveNoteRepository(noteBox ?? Hive.box<Note>('notes'));
  }

  SettingsRepository? _resolveSettingsRepository() {
    if (settingsRepository != null) return settingsRepository;
    final box = settingsBox ??
        (Hive.isBoxOpen('settings') ? Hive.box('settings') : null);
    return box != null ? HiveSettingsRepository(box) : null;
  }

  @override
  Widget build(BuildContext context) {
    final resolvedNotesRepo = _resolveNoteRepository();
    final resolvedSettingsRepo = _resolveSettingsRepository();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => NoteProvider(
            noteRepository: resolvedNotesRepo,
            settingsRepository: resolvedSettingsRepo,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(
            settingsRepository: resolvedSettingsRepo,
          ),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) => MaterialApp(
          title: 'Note App',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
