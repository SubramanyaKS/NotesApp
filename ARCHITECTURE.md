# Architecture Guide

This document describes the architecture, design principles, data flow, and testing strategy of **Notes App**.

## High-Level Overview

Notes App follows a clean, layered Flutter architecture designed around **SOLID principles** and **unidirectional state flow** using `Provider` and `Hive`.

```mermaid
flowchart TD
    UI["Screens & Reusable Widgets<br/>(lib/screen/, lib/widgets/)"]
    State["State Management<br/>(NoteProvider, ThemeProvider)"]
    Domain["Domain Logic & Utilities<br/>(NoteQuery, NoteSortOption, FeedbackHelper)"]
    Repo["Repository Interfaces<br/>(NoteRepository, SettingsRepository)"]
    Storage["Concrete Persistence<br/>(HiveNoteRepository, HiveSettingsRepository)"]
    Hive[("Hive Local Boxes<br/>notes / settings")]

    UI -->|user actions| State
    State -->|notifyListeners| UI
    State -->|filter / sort| Domain
    State -->|depends on abstractions| Repo
    Repo -.->|implemented by| Storage
    Storage --> Hive
```

## Layer Responsibilities

### 1. Models (`lib/models/`)
- **`Note`** (`note.dart` + generated `note.g.dart`): Core Hive entity (`@HiveType(typeId: 0)`) holding `id`, `title`, `body`, `created`, `priority`, `pinned`, `updatedAt`, `tags`, and `archived`.
- **Schema Evolution**: New fields (`updatedAt`, `tags`, `archived`) are appended with new `@HiveField` indices and nullable or `defaultValue` fallbacks so existing on-disk notes deserialize safely without destructive migrations.

### 2. Repositories (`lib/repositories/`)
- **`NoteRepository`** & **`HiveNoteRepository`**: Abstracts CRUD persistence for notes.
- **`SettingsRepository`** & **`HiveSettingsRepository`**: Abstracts key-value user preferences (`themeMode`, `isGridView`, `sortField`, `sortAscending`).
- Providers depend strictly on these interfaces rather than Hive's `Box` API, enabling easy storage replacement and isolated testing.

### 3. State Management (`lib/provider/`)
- **`NoteProvider`**: Coordinates note mutations (add, update, delete, restore, pin, archive) and UI view state (active vs. archive view, search query, priority/tag filters, sort option, grid/list mode). Delegates filtering and sorting execution to `NoteQuery` and `NoteSortOption`.
- **`ThemeProvider`**: Manages `ThemeMode` (`system`, `light`, `dark`) and persists user selections via `SettingsRepository`.

### 4. Domain Utilities & Theme (`lib/utils/`)
- **`NoteSortOption`**: Enum encapsulating sort metadata (`field`, `ascending`, `label`) and comparison logic (`compare(a, b)`), eliminating magic strings and `switch`/`if-else` chains.
- **`NoteQuery`**: Pure filtering, tag extraction, and pinned-first sorting engine.
- **`FeedbackHelper`**: Centralized snackbars, toasts, and confirmation dialogs (delete & discard).
- **`AppTheme`**: Material 3 light and dark themes (`ColorScheme`, `TextTheme`, card/appbar/FAB styling).
- **`Priority` & `utils.dart`**: Priority enum, brightness-aware `PriorityStyle`, and `intl` date formatting.

### 5. Presentation Layer (`lib/screen/` & `lib/widgets/`)
- **Screens (`lib/screen/`)** orchestrate navigation, controllers, and provider bindings:
  - `HomeScreen`: Composes header, search bar, filter bar, empty state, and list/grid views.
  - `CreateNoteScreen`: New note form with `PopScope` unsaved-changes protection.
  - `ViewNoteScreen`: Read/edit note details with copy, pin, archive, cancel-edit, and delete actions.
- **Widgets (`lib/widgets/`)** are standalone, reusable, callback-driven components with no direct coupling to providers:
  - `HomeHeader` & `HeaderActionButton`
  - `NoteSearchBar`
  - `NoteFilterBar` & `FilterChipButton`
  - `NoteCard` (supports both list and 2-column grid layouts)
  - `SwipeableNoteTile` (entrance animation + dual-direction swipe for Archive/Delete)
  - `EmptyNotesState`
  - `PrioritySelector`
  - `TagEditor`
  - `EditorStatsBar`
  - `CustomToast`

### 6. Composition Root (`lib/main.dart`)
- Initializes Hive boxes (`notes` and `settings`), constructs concrete repositories (`HiveNoteRepository`, `HiveSettingsRepository`), and injects them into `MultiProvider`.
- `MyApp` accepts optional repository/box overrides for fast, isolated widget testing.

## SOLID Principles Applied

| Principle | How It Is Applied |
|-----------|-------------------|
| **Single Responsibility (SRP)** | Filtering/sorting lives in `NoteQuery`; dialogs/toasts live in `FeedbackHelper`; screens compose standalone widgets from `lib/widgets/`. |
| **Open/Closed (OCP)** | `NoteSortOption` encapsulates sort behavior—new sort modes are added as enum entries without modifying UI `if/else` chains. |
| **Liskov Substitution (LSP)** | Any `NoteRepository` or `SettingsRepository` implementation can replace Hive storage without changing provider behavior. |
| **Interface Segregation (ISP)** | Providers use narrow repository interfaces instead of Hive's full `Box` API; `NoteCard` receives only the callbacks it needs. |
| **Dependency Inversion (DIP)** | `NoteProvider` and `ThemeProvider` have zero Hive imports and depend only on repository abstractions injected at the composition root. |

## Testing Strategy

- **Unit Tests (`test/notedata_test.dart`)**: Test `NoteProvider` + `HiveNoteRepository` against isolated temporary Hive directories covering CRUD, search, case-insensitive sorting, `updatedAt`, `#tags`, archiving, restore, and preference persistence.
- **Widget Tests (`test/widget_test.dart`)**: Test end-to-end user flows (`MyApp` with in-memory Hive boxes via `bytes: Uint8List(0)` to avoid disk I/O in `FakeAsync`) covering creation, search, editing, cancel-edit, dark mode toggle, priority/tag filtering, grid/list toggle, swipe-to-delete + Undo, unsaved-changes dialog, word counter, and Archive workflows.
