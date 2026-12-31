import 'package:flutter/material.dart';
import 'package:notesapp/models/note.dart';
import 'package:notesapp/provider/note_provider.dart';
import 'package:notesapp/utils/priority.dart';
import 'package:notesapp/utils/utils.dart';
import 'package:notesapp/widgets/custom_toast.dart';
import 'package:notesapp/widgets/priority_selector.dart';
import 'package:provider/provider.dart';

class ViewNoteScreen extends StatefulWidget {
  final Note note;
  const ViewNoteScreen({super.key, required this.note});

  @override
  State<ViewNoteScreen> createState() => _ViewNoteScreenState();
}

class _ViewNoteScreenState extends State<ViewNoteScreen> {
  final titleController = TextEditingController();
  final bodyController = TextEditingController();
  bool editable = false;
  late bool _pinned;
  Priority? _priority;

  @override
  void initState() {
    super.initState();
    titleController.text = widget.note.title;
    bodyController.text = widget.note.body;
    _priority = priorityFromString(widget.note.priority) ?? Priority.low;
    _pinned = widget.note.pinned;
  }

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
        title: Text(editable ? 'Edit Note' : 'Note Details'),
        actions: [
          IconButton(
            tooltip: _pinned ? 'Unpin Note' : 'Pin Note',
            onPressed: () {
              context.read<NoteProvider>().pinNote(widget.note);
              setState(() {
                _pinned = widget.note.pinned;
              });
            },
            icon: Icon(
              _pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              color:
                  _pinned ? colorScheme.primary : colorScheme.onSurfaceVariant,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: editable ? 'Editing' : 'Edit Note',
              onPressed: () {
                if (!editable) {
                  setState(() {
                    editable = true;
                  });
                }
              },
              icon: Icon(
                editable ? Icons.edit_rounded : Icons.edit_outlined,
                color: editable
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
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
                readOnly: !editable,
                controller: titleController,
                textCapitalization: TextCapitalization.sentences,
                style: theme.textTheme.headlineSmall,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Title',
                  hintStyle: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    formatNoteDate(widget.note.created, includeTime: true),
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'PRIORITY',
                style: theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              PrioritySelector(
                selected: _priority,
                enabled: editable,
                onChanged: (value) {
                  if (!editable) return;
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
                  readOnly: !editable,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  controller: bodyController,
                  textCapitalization: TextCapitalization.sentences,
                  style: theme.textTheme.bodyLarge,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Your note',
                    hintStyle: theme.textTheme.bodyLarge?.copyWith(
                      color:
                          colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: editable
          ? Consumer<NoteProvider>(
              builder: (context, provider, _) => FloatingActionButton(
                onPressed: () => _saveNote(provider),
                tooltip: 'Save Note',
                child: const Icon(Icons.save),
              ),
            )
          : null,
    );
  }

  void _saveNote(NoteProvider provider) {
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

    provider.updateNoteByNote(
      widget.note,
      titleController.text.trim(),
      bodyController.text.trim(),
      _priority!.name,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: CustomToast(
          message: 'Changes saved',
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
