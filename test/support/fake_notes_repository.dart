import 'dart:async';

import 'package:open_note/features/notes/data/note.dart';
import 'package:open_note/features/notes/data/notes_repository.dart';

/// In-memory repository for tests. Push snapshots with [emit].
class FakeNotesRepository implements NotesRepository {
  final Map<String, StreamController<Note?>> _controllers = {};

  /// Every successful save as (noteId, content), in order.
  final List<(String, String)> saved = [];

  /// When set, `save` throws it.
  Object? saveError;

  StreamController<Note?> _controller(String id) =>
      _controllers.putIfAbsent(id, () => StreamController<Note?>.broadcast());

  @override
  Stream<Note?> watch(String noteId) => _controller(noteId).stream;

  @override
  Future<void> save(String noteId, String content) async {
    final error = saveError;
    if (error != null) throw error;
    saved.add((noteId, content));
  }

  void emit(String noteId, String? content, {bool hasPendingWrites = false}) {
    _controller(noteId).add(
      content == null
          ? null
          : Note(noteId: noteId, content: content, updatedOn: DateTime(2026), hasPendingWrites: hasPendingWrites),
    );
  }

  void emitError(String noteId, Object error) => _controller(noteId).addError(error);
}
