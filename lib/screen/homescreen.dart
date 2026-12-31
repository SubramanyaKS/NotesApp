import 'package:flutter/material.dart';
import 'package:notesapp/provider/note_provider.dart';
import 'package:notesapp/provider/theme_provider.dart';
import 'package:notesapp/screen/createnotescreen.dart';
import 'package:notesapp/screen/viewnote_screen.dart';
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
                      Consumer<ThemeProvider>(
                        builder: (_, themeProvider, __) {
                          final isDark = theme.brightness == Brightness.dark;
                          return IconButton(
                            tooltip: isDark
                                ? 'Switch to light mode'
                                : 'Switch to dark mode',
                            padding: EdgeInsets.zero,
                            onPressed: () =>
                                themeProvider.toggleTheme(theme.brightness),
                            icon: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: colorScheme.outlineVariant
                                      .withValues(alpha: 0.6),
                                ),
                              ),
                              child: Icon(
                                isDark
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                size: 20,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 4),
                      PopupMenuButton<String>(
                        tooltip: 'Sort',
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        icon: Container(
                          padding: const EdgeInsets.all(10),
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
                        onSelected: (val) {
                          final noteProvider = context.read<NoteProvider>();
                          if (val == 'Title Asc') {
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
                          return sortOptions.entries.map((entry) {
                            return PopupMenuItem<String>(
                              value: entry.key,
                              child: Text(
                                entry.value,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList();
                        },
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
              const SizedBox(height: 18),
              Expanded(
                child: Consumer<NoteProvider>(
                  builder: (_, provider, __) {
                    final notes = provider.filteredNotes;
                    if (notes.isEmpty) {
                      final isSearching =
                          provider.searchQuery.trim().isNotEmpty;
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
                                  isSearching
                                      ? Icons.search_off_rounded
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
                                isSearching
                                    ? 'Try searching with a different keyword.'
                                    : 'Tap the button below to create your first note.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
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
                          child: GestureDetector(
                            onLongPress: () => provider.pinNote(note),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ViewNoteScreen(note: note),
                              ),
                            ),
                            child: NoteCard(note: note),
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
}
