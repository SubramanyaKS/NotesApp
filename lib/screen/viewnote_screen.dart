import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notesapp/models/note.dart';
import 'package:notesapp/provider/note_provider.dart';
import 'package:notesapp/utils/priority.dart';
import 'package:notesapp/utils/utils.dart';
import 'package:notesapp/widgets/custom_toast.dart';
import 'package:notesapp/widgets/editor_stats_bar.dart';
import 'package:notesapp/widgets/priority_selector.dart';
import 'package:notesapp/widgets/tag_editor.dart';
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
  bool _isSaving = false;
  late bool _pinned;
  late List<String> _tags;
  Priority? _priority;

  bool get _tagsChanged {
    if (_tags.length != widget.note.tags.length) return true;
    for (int i = 0; i < _tags.length; i++) {
      if (_tags[i] != widget.note.tags[i]) return true;
    }
    return false;
  }

  bool get _hasUnsavedChanges =>
      editable &&
      (titleController.text != widget.note.title ||
          bodyController.text != widget.note.body ||
          _priority?.name != widget.note.priority ||
          _tagsChanged);

  @override
  void initState() {
    super.initState();
    titleController.text = widget.note.title;
    bodyController.text = widget.note.body;
    _priority = priorityFromString(widget.note.priority) ?? Priority.low;
    _pinned = widget.note.pinned;
    _tags = List<String>.from(widget.note.tags);
    titleController.addListener(_onTextChanged);
    bodyController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    titleController.removeListener(_onTextChanged);
    bodyController.removeListener(_onTextChanged);
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  void _cancelEditing() {
    setState(() {
      titleController.text = widget.note.title;
      bodyController.text = widget.note.body;
      _priority = priorityFromString(widget.note.priority) ?? Priority.low;
      _tags = List<String>.from(widget.note.tags);
      editable = false;
    });
  }

  Future<bool> _confirmDiscard(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Discard changes?'),
        content: const Text(
          'You have unsaved edits. Are you sure you want to leave without saving?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _copyNote(BuildContext context) async {
    final content = '${titleController.text}\n\n${bodyController.text}'.trim();
    await Clipboard.setData(ClipboardData(text: content));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: CustomToast(
          message: 'Copied to clipboard',
          color: Color(0xFF2E7D32),
          icons: Icons.check_circle_rounded,
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final colorScheme = Theme.of(context).colorScheme;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Delete note?'),
        content: Text(
          '"${widget.note.title}" will be permanently deleted and cannot be recovered.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && context.mounted) {
      context.read<NoteProvider>().removeNote(widget.note);
      setState(() => _isSaving = true);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      canPop: _isSaving || !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldDiscard = await _confirmDiscard(context);
        if (shouldDiscard && context.mounted) {
          setState(() => _isSaving = true);
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(editable ? 'Edit Note' : 'Note Details'),
          actions: [
            IconButton(
              tooltip: 'Copy Note',
              onPressed: () => _copyNote(context),
              icon: Icon(
                Icons.copy_rounded,
                size: 20,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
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
            if (editable)
              IconButton(
                tooltip: 'Cancel Edit',
                onPressed: _cancelEditing,
                icon: Icon(
                  Icons.close_rounded,
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else
              IconButton(
                tooltip: 'Edit Note',
                onPressed: () {
                  setState(() {
                    editable = true;
                  });
                },
                icon: Icon(
                  Icons.edit_outlined,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: IconButton(
                tooltip: 'Delete Note',
                onPressed: () => _confirmDelete(context),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: colorScheme.error,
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
                      color:
                          colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Created ${formatNoteDate(widget.note.created, includeTime: true)}',
                          style: theme.textTheme.labelMedium,
                        ),
                      ],
                    ),
                    if (widget.note.updatedAt != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_calendar_rounded,
                            size: 14,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Edited ${formatNoteDate(widget.note.updatedAt!, includeTime: true)}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                  ],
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
                  enabled: editable,
                  onChanged: (value) {
                    if (!editable) return;
                    setState(() => _priority = value);
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'TAGS',
                  style: theme.textTheme.labelMedium?.copyWith(
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                TagEditor(
                  tags: _tags,
                  enabled: editable,
                  suggestions: context.read<NoteProvider>().allTags,
                  onChanged: (tags) {
                    if (!editable) return;
                    setState(() => _tags = tags);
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
                        color: colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.55),
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                EditorStatsBar(text: bodyController.text),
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
      ),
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
      tags: _tags,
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
    setState(() => _isSaving = true);
    Navigator.pop(context);
  }
}
