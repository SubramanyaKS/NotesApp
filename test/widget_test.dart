import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:notesapp/main.dart';
import 'package:notesapp/models/note.dart';

void main() {
  late Box<Note> noteBox;

  setUpAll(() {
    if (!Hive.isAdapterRegistered(NoteAdapter().typeId)) {
      Hive.registerAdapter(NoteAdapter());
    }
  });

  setUp(() async {
    noteBox = await Hive.openBox<Note>('notes', bytes: Uint8List(0));
  });

  tearDown(() async {
    if (noteBox.isOpen) {
      await noteBox.close();
    }
  });

  testWidgets('Shows empty state when there are no notes',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(noteBox: noteBox));
    await tester.pumpAndSettle();

    expect(find.text('Notes App'), findsOneWidget);
    expect(find.text('No Notes Found'), findsOneWidget);
  });

  testWidgets('Creates a note and filters with search',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(noteBox: noteBox));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Create Note'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'), 'Buy Milk');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Your note'), '2 liters of milk');

    await tester.tap(find.byIcon(Icons.save));
    await tester.pumpAndSettle();

    expect(find.text('Buy Milk'), findsOneWidget);
    expect(find.text('No Notes Found'), findsNothing);

    await tester.enterText(find.byType(SearchBar), 'does-not-exist');
    await tester.pumpAndSettle();

    expect(find.text('No Notes Found'), findsOneWidget);
    expect(find.text('Buy Milk'), findsNothing);

    await tester.enterText(find.byType(SearchBar), '');
    await tester.pumpAndSettle();

    expect(find.text('Buy Milk'), findsOneWidget);
  });

  testWidgets('Opens note in view screen and edits it',
      (WidgetTester tester) async {
    await noteBox.add(Note(
      id: 1,
      title: 'Meeting Notes',
      body: 'Discuss roadmap',
      created: DateTime(2025, 1, 1),
      priority: 'low',
      pinned: false,
    ));

    await tester.pumpWidget(MyApp(noteBox: noteBox));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Meeting Notes'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Save Note'), findsNothing);

    await tester.tap(find.byTooltip('Edit Note'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Save Note'), findsOneWidget);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Meeting Notes'), 'Updated Meeting');
    await tester.tap(find.byTooltip('Save Note'));
    await tester.pumpAndSettle();

    expect(find.text('Updated Meeting'), findsOneWidget);
  });

  testWidgets('Toggles between light and dark mode and persists setting',
      (WidgetTester tester) async {
    final settingsBox = await Hive.openBox('settings_test', bytes: Uint8List(0));
    addTearDown(() async {
      if (settingsBox.isOpen) {
        await settingsBox.close();
      }
    });

    await tester.pumpWidget(MyApp(noteBox: noteBox, settingsBox: settingsBox));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Switch to dark mode'), findsOneWidget);

    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Switch to light mode'), findsOneWidget);
    expect(settingsBox.get('themeMode'), 'dark');

    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Switch to dark mode'), findsOneWidget);
    expect(settingsBox.get('themeMode'), 'light');
  });

  testWidgets('Filters notes by priority chip and toggles grid/list view',
      (WidgetTester tester) async {
    await noteBox.add(Note(
      id: 1,
      title: 'High Priority Task',
      body: 'Urgent body',
      created: DateTime(2025, 1, 1),
      priority: 'high',
      pinned: false,
    ));
    await noteBox.add(Note(
      id: 2,
      title: 'Low Priority Task',
      body: 'Relaxed body',
      created: DateTime(2025, 1, 2),
      priority: 'low',
      pinned: false,
    ));

    await tester.pumpWidget(MyApp(noteBox: noteBox));
    await tester.pumpAndSettle();

    expect(find.text('High Priority Task'), findsOneWidget);
    expect(find.text('Low Priority Task'), findsOneWidget);

    await tester.tap(find.text('High').first);
    await tester.pumpAndSettle();

    expect(find.text('High Priority Task'), findsOneWidget);
    expect(find.text('Low Priority Task'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.text('Low Priority Task'), findsOneWidget);

    await tester.tap(find.byTooltip('Switch to grid view'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.byTooltip('Switch to list view'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsNothing);
  });

  testWidgets('Swipe to delete removes note and UNDO restores it',
      (WidgetTester tester) async {
    await noteBox.add(Note(
      id: 10,
      title: 'Swipe Me',
      body: 'Temporary note',
      created: DateTime(2025, 1, 1),
      priority: 'medium',
      pinned: false,
    ));

    await tester.pumpWidget(MyApp(noteBox: noteBox));
    await tester.pumpAndSettle();

    expect(find.text('Swipe Me'), findsOneWidget);

    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Swipe Me'), findsNothing);
    expect(find.text('UNDO'), findsOneWidget);

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();

    expect(find.text('Swipe Me'), findsOneWidget);
  });

  testWidgets('Shows discard dialog on unsaved note and live word count',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(noteBox: noteBox));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Create Note'));
    await tester.pumpAndSettle();

    expect(find.text('0 words • 0 chars'), findsOneWidget);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Your note'), 'Hello Flutter world');
    await tester.pump();

    expect(find.text('3 words • 19 chars'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Discard note?'), findsOneWidget);

    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(find.text('Notes App'), findsOneWidget);
  });

  testWidgets('Cancel edit reverts changes and delete works from View screen',
      (WidgetTester tester) async {
    await noteBox.add(Note(
      id: 99,
      title: 'Original Title',
      body: 'Original body text',
      created: DateTime(2025, 1, 1),
      priority: 'low',
      pinned: false,
    ));

    await tester.pumpWidget(MyApp(noteBox: noteBox));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Original Title'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit Note'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Original Title'), 'Modified');
    await tester.pump();

    await tester.tap(find.byTooltip('Cancel Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Original Title'), findsOneWidget);
    expect(find.byTooltip('Save Note'), findsNothing);

    await tester.tap(find.byTooltip('Delete Note'));
    await tester.pumpAndSettle();

    expect(find.text('Delete note?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('No Notes Found'), findsOneWidget);
  });

  testWidgets('Creates a note with tags and filters by tag chip',
      (WidgetTester tester) async {
    await noteBox.add(Note(
      id: 1,
      title: 'Personal Journal',
      body: 'Weekend reflection',
      created: DateTime(2025, 1, 1),
      priority: 'low',
      pinned: false,
      tags: ['Personal'],
    ));

    await tester.pumpWidget(MyApp(noteBox: noteBox));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Create Note'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'), 'Project Spec');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Your note'), 'API design details');
    await tester.tap(find.text('+ Work'));
    await tester.pumpAndSettle();

    expect(find.text('#Work'), findsOneWidget);

    await tester.tap(find.byTooltip('Save Note'));
    await tester.pumpAndSettle();

    expect(find.text('Project Spec'), findsOneWidget);
    expect(find.text('Personal Journal'), findsOneWidget);

    await tester.tap(find.text('#Work').first);
    await tester.pumpAndSettle();

    expect(find.text('Project Spec'), findsOneWidget);
    expect(find.text('Personal Journal'), findsNothing);
  });

  testWidgets('Archives a note, views it in Archive, and unarchives it',
      (WidgetTester tester) async {
    await noteBox.add(Note(
      id: 77,
      title: 'Tax Docs',
      body: 'Receipts for 2026',
      created: DateTime(2026, 1, 1),
      priority: 'medium',
      pinned: false,
    ));

    await tester.pumpWidget(MyApp(noteBox: noteBox));
    await tester.pumpAndSettle();

    expect(find.text('Tax Docs'), findsOneWidget);

    await tester.tap(find.byTooltip('Archive Note'));
    await tester.pumpAndSettle();

    expect(find.text('Tax Docs'), findsNothing);
    expect(find.text('No Notes Found'), findsOneWidget);

    await tester.tap(find.byTooltip('View Archive'));
    await tester.pumpAndSettle();

    expect(find.text('Archive'), findsOneWidget);
    expect(find.text('Tax Docs'), findsOneWidget);
    expect(find.byTooltip('Create Note'), findsNothing);

    await tester.tap(find.byTooltip('Unarchive Note'));
    await tester.pumpAndSettle();

    expect(find.text('No Archived Notes'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to Notes'));
    await tester.pumpAndSettle();

    expect(find.text('Tax Docs'), findsOneWidget);
  });
}
