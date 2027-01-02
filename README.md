# Notes App

A clean, modern, and offline-first **Notes App** built with **Flutter**, **Provider**, and **Hive**. Create, organize, search, filter, and manage your notes effortlessly with full light and dark mode support.

## Features

- **Full CRUD Management**: Create, view, edit, and delete notes seamlessly (from both the home screen and note details screen).
- **Editor Safeguards & Utilities**: Unsaved-changes confirmation dialog (`PopScope`), cancel-edit mode, one-tap copy to clipboard, and live word & character counter.
- **Priority Levels & Custom Tags**: Assign `High`, `Medium`, or `Low` priority with accessible color-coded accents and badges, and organize notes with custom `#tags` and quick-pick suggestions.
- **Pin Notes**: Pin important notes from the create/view screens or by long-pressing a card—pinned notes automatically stay at the top.
- **Search & Filter Chips**: Real-time search across titles, bodies, and tags, plus quick filter chips (`All`, `Pinned`, `High`, `Medium`, `Low`, and active `#tags`).
- **Sorting Options**: Sort notes by recently updated, title (`A–Z` / `Z–A`), or creation order (`Oldest` / `Newest`) with an active sort indicator and persisted preference.
- **Last Edited Tracking**: Tracks both creation and last-modified timestamps (`updatedAt`) on every edited note.
- **Grid & List Layouts**: Switch between a spacious list view and a compact 2-column grid view (persisted across restarts).
- **Swipe Actions with Undo**: Swipe notes left to delete or swipe right to archive/unarchive in list view—both with an instant **UNDO** snackbar.
- **Archive View**: Archive notes out of your main list (via swipe, card button, or details screen) and browse or restore them anytime from the dedicated Archive view.
- **Light & Dark Mode**: Material 3 light and dark themes with persisted theme preference stored in Hive.
- **Offline-First Storage**: Fast, lightweight local persistence powered by Hive.

## Project Structure

```text
lib/
├── main.dart
├── models/
│   ├── note.dart
│   └── note.g.dart
├── provider/
│   ├── note_provider.dart
│   └── theme_provider.dart
├── repositories/
│   ├── note_repository.dart
│   └── settings_repository.dart
├── screen/
│   ├── homescreen.dart
│   ├── createnotescreen.dart
│   └── viewnote_screen.dart
├── utils/
│   ├── feedback_helper.dart
│   ├── note_query.dart
│   ├── note_sort_option.dart
│   ├── priority.dart
│   ├── theme.dart
│   └── utils.dart
└── widgets/
    ├── custom_toast.dart
    ├── editor_stats_bar.dart
    ├── empty_notes_state.dart
    ├── home_header.dart
    ├── note_card.dart
    ├── note_filter_bar.dart
    ├── note_search_bar.dart
    ├── priority_selector.dart
    ├── swipeable_note_tile.dart
    └── tag_editor.dart
test/
├── notedata_test.dart
└── widget_test.dart
```

## Prerequisites

Before you begin, ensure you have the following installed:

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (Dart SDK `^3.5.4`)
- Android Studio, Xcode, or VS Code

## Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/SubramanyaKS/NotesApp.git
cd NotesApp
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Generate Hive Adapters (if modifying models)

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Run the App

```bash
flutter run
```

### 5. Run Tests & Static Analysis

```bash
flutter analyze
flutter test
```

## Hive Database Schema

### `Note` Model (`notes` box)

| Field       | Type           | Description                              |
|-------------|----------------|------------------------------------------|
| `id`        | `int`          | Unique timestamp-based note ID           |
| `title`     | `String`       | Title of the note                        |
| `body`      | `String`       | Content of the note                      |
| `created`   | `DateTime`     | Creation timestamp of the note           |
| `priority`  | `String`       | Priority level (`low`/`medium`/`high`)   |
| `pinned`    | `bool`         | Whether the note is pinned               |
| `updatedAt` | `DateTime?`    | Last edited timestamp (nullable)         |
| `tags`      | `List<String>` | Custom category tags assigned to note    |
| `archived`  | `bool`         | Whether the note is archived             |

### App Preferences (`settings` box)

| Key             | Type     | Description                                       |
|-----------------|----------|---------------------------------------------------|
| `themeMode`     | `String` | Saved theme preference (`light`/`dark`/`system`)  |
| `isGridView`    | `bool`   | Saved layout mode (`true` = grid, `false` = list) |
| `sortField`     | `String` | Saved sort field (`updated`, `title`, or `index`) |
| `sortAscending` | `bool`   | Saved sort direction (`true` = asc, `false` = desc) |

## Documentation

- [Architecture Guide](ARCHITECTURE.md) — Layered design, SOLID principles, and data flow
- [Changelog](CHANGELOG.md) — Version history and release notes
- [Code of Conduct](CODE_OF_CONDUCT.md) — Community standards for contributors
- [Screenshots](SCREENSHOT.md) — Application screenshots

## Packages Used

- **[Hive](https://pub.dev/packages/hive)** & **[Hive Flutter](https://pub.dev/packages/hive_flutter)**: Fast, lightweight local key-value database.
- **[Provider](https://pub.dev/packages/provider)**: State management for notes and app theming.
- **[Intl](https://pub.dev/packages/intl)**: Clean date and timestamp formatting.

## Contributing

Feel free to open issues or submit pull requests for bug fixes, new features, or improvements.

1. Fork the repo
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the **MIT License**. See the [LICENSE](LICENSE) file for details.
