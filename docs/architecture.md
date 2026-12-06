# Architecture

Open Note is a small app, so the structure is about keeping three concerns apart: **how data is stored**, **how text is kept in sync**, and **how it looks**.

## Layers

```mermaid
flowchart TB
    subgraph presentation
      P[NotePage / NoteEditor / FloatingToolbar]
    end
    subgraph application
      C[NoteSyncController<br/>ChangeNotifier]
    end
    subgraph domain
      M[TextMerger]
      N[NoteName]
    end
    subgraph data
      R[NotesRepository<br/>interface]
      FR[FirestoreNotesRepository]
    end
    P -- context.select / read --> C
    C --> M
    C --> R
    R -.implemented by.-> FR
    FR --> DB[(Cloud Firestore)]
```

- **presentation** only renders state and forwards user actions. It reads the controller with `context.select`, so only the parts that depend on a value rebuild (for example, only the status badge reacts to the save state).
- **application** (`NoteSyncController`) owns the editor's `TextEditingController`, the 3 second debounce, the save state machine and the handling of remote snapshots.
- **domain** is plain Dart with no Firebase or widget dependencies: `NoteName` (validation and secure random names) and `TextMerger` (three-way merge and caret mapping). Both are unit tested.
- **data** hides Firestore behind `NotesRepository`. Tests use a fake implementation, so the sync logic is tested without Firebase.

## Dependency injection

`provider` wires it together:

- `OpenNoteApp` provides one `NotesRepository` for the whole app.
- Each note route creates its own `ChangeNotifierProvider<NoteSyncController>`, which is disposed when you leave the page.

## Sync flow

```mermaid
sequenceDiagram
    participant U as User
    participant C as NoteSyncController
    participant R as NotesRepository
    participant F as Firestore
    U->>C: types (onEdited)
    Note over C: status = pending, restart 3 s timer
    C->>R: save(noteId, text) after 3 s idle
    R->>F: set(note)
    F-->>C: snapshot (our own write)
    Note over C: ignored while hasPendingWrites
    F-->>C: snapshot (another device's edit)
    C->>C: TextMerger.merge(base, remote, local, selection)
    C-->>U: editor updated, caret preserved
```

### Merging

The controller remembers `base`, the last text known to match the server. When a remote snapshot arrives:

1. If it equals `base`, nothing changed.
2. If it equals the local text, the devices have converged; `base` is updated.
3. Otherwise the change `base -> remote` is turned into patches (`diff_match_patch`) and applied to the **local** text. The caret is then mapped through the diff between the old and new local text, so inserting text before the caret moves it, and inserting after it does not.

### Save states

`saved` -> `pending` (edited, waiting for the debounce) -> `saving` -> `saved`, or `error`. A failed save keeps the text and shows "Not saved. Retry". If you leave the page with unsaved edits, the controller sends them as a last best-effort write.

## UI

`core/theme` holds the design tokens (spacing, radii, motion, colors) and the Material 3 theme for light and dark. The note page is a full-bleed editor in a centered, readable column with a floating pill toolbar. Sheets open as bottom sheets on narrow screens and dialogs on wide ones (`shared/adaptive_sheet.dart`).

Browser-only code (file download, opening links) sits behind conditional exports in `shared/`, so the rest of the app compiles and is tested on the Dart VM.
