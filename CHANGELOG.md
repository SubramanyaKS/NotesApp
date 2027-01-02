# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2027-01-02

### Added
- **Light & Dark Mode**: Material 3 `AppTheme.lightTheme` and `AppTheme.darkTheme` powered by `ThemeProvider`, persisted in Hive (`settings` box).
- **Categories / Tags**: Custom `#tags` with `TagEditor`, quick-pick suggestions, card tag pills, `#tag` filter chips, and tag-inclusive search.
- **Last Edited Tracking (`updatedAt`)**: Tracks when notes are modified, displays `Edited` timestamps on cards and details, and adds **Sort by Recently Updated**.
- **Archive View**: Archive and unarchive notes via swipe-right, card button, or details screen, with a dedicated Archive view and header badge indicator.
- **Grid & List View Toggle**: Switch between list and 2-column grid layouts with persisted preference.
- **Priority & Pinned Filter Chips**: Filter notes by `All`, `Pinned`, `High`, `Medium`, `Low`, and active `#tags`.
- **Swipe Actions with Undo**: Swipe left to delete or right to archive/unarchive in list view with an instant **UNDO** snackbar.
- **Editor Safeguards & Utilities**: Unsaved-changes discard confirmation (`PopScope`), cancel-edit mode, copy-to-clipboard, delete from note details screen, and live word/character counter (`EditorStatsBar`).
- **SOLID Architecture**: Introduced `NoteRepository`, `SettingsRepository`, `NoteSortOption`, `NoteQuery`, `FeedbackHelper`, and separated reusable UI widgets under `lib/widgets/`.
- **Automated Test Suite**: 23 passing unit and widget tests using isolated Hive storage.

### Changed
- Redesigned UI typography, spacing, alignment, and accessible priority colors across all screens.
- Formatted dates with `intl` instead of raw string slicing.
- Persisted sort selection and layout mode across app restarts, with active sort checkmark indicator.
- Removed redundant direct `path_provider_android` dependency from `pubspec.yaml`.

### Fixed
- Fixed empty search results falling back to displaying all notes instead of `"No Notes Found"`.
- Fixed case-sensitive title sorting bug.
- Fixed pinned notes not sorting to the top of the list.
- Fixed search and sort state resetting after add/update/delete/pin mutations.
- Fixed priority selector remaining editable while in read-only view mode.
- Fixed `TextEditingController` and `FocusNode` disposal leaks across screens.
- Fixed note body vertical alignment (`TextAlignVertical.top`) and long list animation delay scaling.
- Resolved all `flutter analyze` warnings and info lints.

## [1.0.0] - 2025-01-01

### Added
- Initial offline Notes App built with Flutter, Provider, and Hive.
- Basic create, read, update, and delete note operations.
- Priority levels (`low`, `medium`, `high`) with color-coded cards.
- Basic search, title/index sorting, and long-press pin support.
