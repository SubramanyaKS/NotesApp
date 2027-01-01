import 'package:flutter/material.dart';
import 'package:notesapp/models/note.dart';
import 'package:notesapp/provider/note_provider.dart';
import 'package:notesapp/provider/theme_provider.dart';
import 'package:notesapp/screen/createnotescreen.dart';
import 'package:notesapp/screen/viewnote_screen.dart';
import 'package:notesapp/utils/priority.dart';
import 'package:notesapp/utils/utils.dart';
import 'package:notesapp/widgets/note_card.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  bool searchFocused = false;

  @override
  void initState() {
    super.initState();
    searchFocusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    setState(() => searchFocused = searchFocusNode.hasFocus);
  }

  @override
  void dispose() {
    searchFocusNode.removeListener(_onFocusChange);
    searchFocusNode.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Consumer<NoteProvider>(
                builder: (_, provider, __) {
                  final total = provider.allNotes.length;
                  final subtitle = total == 0
                      ? 'Capture your thoughts'
                      : total == 1
                          ? '1 note'
                          : '$total notes';
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notes App',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      _HeaderActionButton(
                        tooltip: provider.isGridView
                            ? 'Switch to list view'
                            : 'Switch to grid view',
                        icon: provider.isGridView
                            ? Icons.view_agenda_outlined
                            : Icons.grid_view_rounded,
                        onPressed: provider.toggleGridView,
                      ),
                      const SizedBox(width: 8),
                      Consumer<ThemeProvider>(
                        builder: (_, themeProvider, __) {
                          final isDark = theme.brightness == Brightness.dark;
                          return _HeaderActionButton(
                            tooltip: isDark
                                ? 'Switch to light mode'
                                : 'Switch to dark mode',
                            icon: isDark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                            onPressed: () =>
                                themeProvider.toggleTheme(theme.brightness),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        tooltip: 'Sort',
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        onSelected: (val) {
                          final noteProvider = context.read<NoteProvider>();
                          if (val == 'Updated Desc') {
                            noteProvider.sortNotes('updated', false);
                          } else if (val == 'Title Asc') {
                            noteProvider.sortNotes('title', true);
                          } else if (val == 'Title Desc') {
                            noteProvider.sortNotes('title', false);
                          } else if (val == 'Index Asc') {
                            noteProvider.sortNotes('index', true);
                          } else if (val == 'Index Desc') {
                            noteProvider.sortNotes('index', false);
                          }
                        },
                        itemBuilder: (context) {
                          final activeKey = provider.activeSortKey;
                          return sortOptions.entries.map((entry) {
                            final isSelected = activeKey == entry.key;
                            return PopupMenuItem<String>(
                              value: entry.key,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.value,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: isSelected
                                            ? colorScheme.primary
                                            : colorScheme.onSurface,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.check_rounded,
                                      size: 18,
                                      color: colorScheme.primary,
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }).toList();
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colorScheme.outlineVariant
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                          child: Icon(
                            Icons.sort_rounded,
                            size: 20,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Consumer<NoteProvider>(
                builder: (_, provider, __) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: searchFocused
                          ? colorScheme.primary
                          : colorScheme.outlineVariant.withValues(alpha: 0.6),
                      width: searchFocused ? 1.5 : 1,
                    ),
                    color: theme.cardColor,
                  ),
                  child: SearchBar(
                    focusNode: searchFocusNode,
                    controller: searchController,
                    elevation: const WidgetStatePropertyAll(0),
                    backgroundColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                    overlayColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 14),
                    ),
                    leading: Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: searchFocused
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    trailing: provider.searchQuery.isNotEmpty
                        ? [
                            IconButton(
                              tooltip: 'Clear search',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                searchController.clear();
                                provider.searchNotes('');
                              },
                            ),
                          ]
                        : null,
                    hintText: 'Search notes...',
                    hintStyle: WidgetStatePropertyAll(
                      theme.textTheme.bodyMedium,
                    ),
                    textStyle: WidgetStatePropertyAll(
                      theme.textTheme.bodyLarge?.copyWith(height: 1.2),
                    ),
                    onChanged: provider.searchNotes,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Consumer<NoteProvider>(
                builder: (_, provider, __) {
                  final tags = provider.allTags;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChipButton(
                              label: 'All',
                              selected: provider.selectedPriority == null &&
                                  provider.selectedTag == null &&
                                  !provider.pinnedOnly,
                              onTap: provider.clearFilters,
                            ),
                            const SizedBox(width: 8),
                            _FilterChipButton(
                              label: 'Pinned',
                              icon: Icons.push_pin_rounded,
                              selected: provider.pinnedOnly,
                              onTap: provider.togglePinnedOnly,
                            ),
                            const SizedBox(width: 8),
                            for (final priority in const [
                              Priority.high,
                              Priority.medium,
                              Priority.low,
                            ]) ...[
                              _FilterChipButton(
                                label: getPriorityStyle(
                                  priority.name,
                                  brightness: theme.brightness,
                                ).label,
                                dotColor: getPriorityStyle(
                                  priority.name,
                                  brightness: theme.brightness,
                                ).accent,
                                selected:
                                    provider.selectedPriority == priority.name,
                                onTap: () => provider.setPriorityFilter(
                                  provider.selectedPriority == priority.name
                                      ? null
                                      : priority.name,
                                ),
                              ),
                              if (priority != Priority.low)
                                const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                      if (tags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: tags.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final tag = entry.value;
                              final isSelected =
                                  provider.selectedTag?.toLowerCase() ==
                                      tag.toLowerCase();
                              return Padding(
                                padding: EdgeInsets.only(
                                  right: idx < tags.length - 1 ? 8 : 0,
                                ),
                                child: _FilterChipButton(
                                  label: '#$tag',
                                  selected: isSelected,
                                  onTap: () => provider.setTagFilter(
                                    isSelected ? null : tag,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Consumer<NoteProvider>(
                  builder: (_, provider, __) {
                    final notes = provider.filteredNotes;
                    if (notes.isEmpty) {
                      final hasFilter = provider.hasActiveFilter;
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer
                                      .withValues(alpha: 0.45),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  hasFilter
                                      ? Icons.filter_list_off_rounded
                                      : Icons.note_alt_outlined,
                                  size: 36,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No Notes Found',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                hasFilter
                                    ? 'Try clearing your search or filter.'
                                    : 'Tap the button below to create your first note.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (provider.isGridView) {
                      return GridView.builder(
                        padding: const EdgeInsets.only(bottom: 92),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.92,
                        ),
                        itemCount: notes.length,
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          return GestureDetector(
                            onLongPress: () => provider.pinNote(note),
                            onTap: () => _openNote(context, note),
                            child: NoteCard(note: note, isGrid: true),
                          );
                        },
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.only(bottom: 92),
                      itemCount: notes.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final note = notes[index];
                        return TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: Duration(
                            milliseconds: 260 + (index.clamp(0, 6) * 45),
                          ),
                          builder: (context, animValue, child) {
                            return Opacity(
                              opacity: animValue,
                              child: Transform.translate(
                                offset: Offset(0, 14 * (1 - animValue)),
                                child: child,
                              ),
                            );
                          },
                          child: Dismissible(
                            key: ValueKey('note_${note.key ?? note.id}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: colorScheme.error,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    color: colorScheme.onError,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Delete',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: colorScheme.onError,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            onDismissed: (_) =>
                                _handleSwipeDelete(context, provider, note),
                            child: GestureDetector(
                              onLongPress: () => provider.pinNote(note),
                              onTap: () => _openNote(context, note),
                              child: NoteCard(note: note),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 300),
              pageBuilder: (_, animation, __) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.08),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    )),
                    child: const CreateNoteScreen(),
                  ),
                );
              },
            ),
          );
        },
        tooltip: 'Create Note',
        child: const Icon(Icons.edit_outlined),
      ),
    );
  }

  void _openNote(BuildContext context, Note note) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ViewNoteScreen(note: note),
      ),
    );
  }

  void _handleSwipeDelete(
    BuildContext context,
    NoteProvider provider,
    Note note,
  ) {
    final deletedCopy = Note(
      id: note.id,
      title: note.title,
      body: note.body,
      created: note.created,
      priority: note.priority,
      pinned: note.pinned,
      updatedAt: note.updatedAt,
      tags: note.tags,
    );
    provider.removeNote(note);

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Text('Deleted "${deletedCopy.title}"'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => provider.restoreNote(deletedCopy),
        ),
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Icon(
            icon,
            size: 20,
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primaryContainer : theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? colorScheme.primary
                : colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
            ],
            if (dotColor != null) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: selected
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
