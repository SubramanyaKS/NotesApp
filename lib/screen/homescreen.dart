import 'package:flutter/material.dart';
import 'package:notesapp/models/note.dart';
import 'package:notesapp/provider/note_provider.dart';
import 'package:notesapp/provider/theme_provider.dart';
import 'package:notesapp/screen/createnotescreen.dart';
import 'package:notesapp/screen/viewnote_screen.dart';
import 'package:notesapp/utils/feedback_helper.dart';
import 'package:notesapp/widgets/empty_notes_state.dart';
import 'package:notesapp/widgets/home_header.dart';
import 'package:notesapp/widgets/note_card.dart';
import 'package:notesapp/widgets/note_filter_bar.dart';
import 'package:notesapp/widgets/note_search_bar.dart';
import 'package:notesapp/widgets/swipeable_note_tile.dart';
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

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Consumer2<NoteProvider, ThemeProvider>(
                builder: (_, noteProvider, themeProvider, __) => HomeHeader(
                  isArchiveView: noteProvider.showArchived,
                  noteCount: noteProvider.showArchived
                      ? noteProvider.archivedCount
                      : noteProvider.activeCount,
                  archivedCount: noteProvider.archivedCount,
                  isGridView: noteProvider.isGridView,
                  isDarkMode: theme.brightness == Brightness.dark,
                  activeSortOption: noteProvider.sortOption,
                  onToggleArchiveView: noteProvider.toggleShowArchived,
                  onToggleGridView: noteProvider.toggleGridView,
                  onToggleTheme: () =>
                      themeProvider.toggleTheme(theme.brightness),
                  onSelectSort: noteProvider.setSortOption,
                ),
              ),
              const SizedBox(height: 16),
              Consumer<NoteProvider>(
                builder: (_, provider, __) => NoteSearchBar(
                  controller: searchController,
                  focusNode: searchFocusNode,
                  isFocused: searchFocused,
                  hasQuery: provider.searchQuery.isNotEmpty,
                  onChanged: provider.searchNotes,
                  onClear: () {
                    searchController.clear();
                    provider.searchNotes('');
                  },
                ),
              ),
              const SizedBox(height: 12),
              Consumer<NoteProvider>(
                builder: (_, provider, __) => NoteFilterBar(
                  showArchived: provider.showArchived,
                  pinnedOnly: provider.pinnedOnly,
                  selectedPriority: provider.selectedPriority,
                  selectedTag: provider.selectedTag,
                  tags: provider.allTags,
                  onClearFilters: provider.clearFilters,
                  onTogglePinnedOnly: provider.togglePinnedOnly,
                  onSelectPriority: provider.setPriorityFilter,
                  onSelectTag: provider.setTagFilter,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Consumer<NoteProvider>(
                  builder: (_, provider, __) {
                    final notes = provider.filteredNotes;
                    if (notes.isEmpty) {
                      return EmptyNotesState(
                        isArchiveView: provider.showArchived,
                        hasActiveFilter: provider.hasActiveFilter,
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
                            onLongPress: provider.showArchived
                                ? null
                                : () => provider.pinNote(note),
                            onTap: () => _openNote(context, note),
                            child: NoteCard(
                              note: note,
                              isGrid: true,
                              onArchiveToggle: () =>
                                  _handleArchive(context, provider, note),
                              onDelete: () => _handleDeleteWithConfirm(
                                context,
                                provider,
                                note,
                              ),
                            ),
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
                        return SwipeableNoteTile(
                          note: note,
                          index: index,
                          isArchiveView: provider.showArchived,
                          onTap: () => _openNote(context, note),
                          onLongPress: provider.showArchived
                              ? null
                              : () => provider.pinNote(note),
                          onSwipeArchive: () =>
                              _handleArchive(context, provider, note),
                          onSwipeDelete: () =>
                              _handleSwipeDelete(context, provider, note),
                          onArchiveToggle: () =>
                              _handleArchive(context, provider, note),
                          onDelete: () => _handleDeleteWithConfirm(
                            context,
                            provider,
                            note,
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
      floatingActionButton: Consumer<NoteProvider>(
        builder: (_, provider, __) {
          if (provider.showArchived) return const SizedBox.shrink();
          return FloatingActionButton(
            onPressed: () => _openCreateNote(context),
            tooltip: 'Create Note',
            child: const Icon(Icons.edit_outlined),
          );
        },
      ),
    );
  }

  void _openCreateNote(BuildContext context) {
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
  }

  void _openNote(BuildContext context, Note note) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ViewNoteScreen(note: note),
      ),
    );
  }

  void _handleArchive(
    BuildContext context,
    NoteProvider provider,
    Note note,
  ) {
    final wasArchived = note.archived;
    final wasPinned = note.pinned;
    provider.toggleArchive(note);

    FeedbackHelper.showUndoSnackBar(
      context,
      message: wasArchived
          ? 'Unarchived "${note.title}"'
          : 'Archived "${note.title}"',
      onUndo: () {
        if (wasArchived) {
          provider.archiveNote(note);
        } else {
          provider.unarchiveNote(note);
          if (wasPinned && !note.pinned) {
            provider.pinNote(note);
          }
        }
      },
    );
  }

  Future<void> _handleDeleteWithConfirm(
    BuildContext context,
    NoteProvider provider,
    Note note,
  ) async {
    final confirmed = await FeedbackHelper.confirmDelete(context, note.title);
    if (confirmed) {
      provider.removeNote(note);
    }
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
      archived: note.archived,
    );
    provider.removeNote(note);

    FeedbackHelper.showUndoSnackBar(
      context,
      message: 'Deleted "${deletedCopy.title}"',
      onUndo: () => provider.restoreNote(deletedCopy),
    );
  }
}
