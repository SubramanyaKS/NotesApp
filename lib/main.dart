import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:notesapp/models/note.dart';
import 'package:notesapp/provider/note_provider.dart';
import 'package:notesapp/screen/homescreen.dart';
import 'package:notesapp/utils/theme.dart';
import 'package:provider/provider.dart';


void main() async{
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(NoteAdapter().typeId)) {
      Hive.registerAdapter(NoteAdapter());
    }
    if (!Hive.isBoxOpen('notes')) {
      await Hive.openBox<Note>('notes');
    }
    debugPrint('Hive initialized successfully');
  } catch (e) {
    debugPrint('Hive initialization error: $e');
  }

  runApp(const MyApp());

}

class MyApp extends StatelessWidget {
  final Box<Note>? noteBox;
  const MyApp({super.key, this.noteBox});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => NoteProvider(noteBox: noteBox),
      builder: (context, child) => MaterialApp(
        title: 'Note App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}