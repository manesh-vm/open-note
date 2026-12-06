import 'package:open_note/features/notes/data/note.dart';

/// Storage boundary for notes. The app depends on this, not on Firestore.
abstract class NotesRepository {
  /// Emits the note whenever it changes, or `null` while it does not exist.
  Stream<Note?> watch(String noteId);

  /// Replaces the note content. Throws if the write is rejected.
  Future<void> save(String noteId, String content);
}
