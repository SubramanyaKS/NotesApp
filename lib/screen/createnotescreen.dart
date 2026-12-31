import 'package:flutter/material.dart';
import 'package:notesapp/models/note.dart';
import 'package:notesapp/provider/note_provider.dart';
import 'package:notesapp/utils/priority.dart';
import 'package:notesapp/widgets/custom_toast.dart';
import 'package:notesapp/widgets/priority_selector.dart';
import 'package:provider/provider.dart';

class CreateNoteScreen extends StatefulWidget {
  const CreateNoteScreen({super.key});

  @override
  State<CreateNoteScreen> createState() => _CreateNoteScreenState();
}

class _CreateNoteScreenState extends State<CreateNoteScreen> {
  Priority? _priority = Priority.low;
  final titleController = TextEditingController();
  final bodyController = TextEditingController();
  bool pinned = false;

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Note'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: pinned ? 'Unpin Note' : 'Pin Note',
              onPressed: () {
                setState(() {
                  pinned = !pinned;
                });
              },
              icon: Icon(
                pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                color:
                    pinned ? colorScheme.primary : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: titleController,
                textCapitalization: TextCapitalization.sentences,
                style: theme.textTheme.headlineSmall,
                decoration: InputDecoration(
                  hintText: 'Title',
                  hintStyle: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'PRIORITY',
                style: theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              PrioritySelector(
                selected: _priority,
                onChanged: (value) {
                  setState(() => _priority = value);
                },
              ),
              const SizedBox(height: 16),
              Divider(
                height: 1,
                color: colorScheme.outlineVariant.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextFormField(
                  controller: bodyController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: theme.textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: 'Your note',
                    hintStyle: theme.textTheme.bodyLarge?.copyWith(
                      color:
                          colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Save Note',
        onPressed: () => _saveNote(context),
        child: const Icon(Icons.save),
      ),
    );
  }

  void _saveNote(BuildContext context) {
    if (titleController.text.trim().isEmpty ||
        bodyController.text.trim().isEmpty ||
        _priority == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: CustomToast(
            message: 'Please complete all fields',
            color: Color(0xFFD32F2F),
            icons: Icons.warning_rounded,
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      );
      return;
    }

    final provider = context.read<NoteProvider>();

    final note = Note(
      id: DateTime.now().millisecondsSinceEpoch,
      title: titleController.text.trim(),
      body: bodyController.text.trim(),
      created: DateTime.now(),
      priority: _priority!.name,
      pinned: pinned,
    );

    provider.addNote(note);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: CustomToast(
          message: 'Note saved',
          color: Color(0xFF2E7D32),
          icons: Icons.check_circle_rounded,
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
    );
    Navigator.pop(context);
  }
}
