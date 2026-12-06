import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:open_note/features/notes/data/note.dart';
import 'package:open_note/features/notes/data/notes_repository.dart';
import 'package:open_note/features/notes/domain/text_merger.dart';

enum SyncStatus { saved, pending, saving, error }

/// Keeps one note's editor text in sync with the repository.
///
/// Edits are saved after [debounce] of inactivity; remote changes are merged
/// into what the user is typing. Exposes [editor] for the text field and
/// notifies listeners when [loading], [status] or [loadFailed] change.
class NoteSyncController extends ChangeNotifier {
  NoteSyncController({
    required NotesRepository repository,
    required this.noteId,
    this.debounce = const Duration(seconds: 3),
  }) : _repository = repository {
    _subscribe();
  }

  final NotesRepository _repository;
  final String noteId;
  final Duration debounce;

  /// Owned by this controller; bind it to the note's text field.
  final TextEditingController editor = TextEditingController();

  StreamSubscription<Note?>? _subscription;
  Timer? _debounceTimer;

  /// Last text known to match the server; the base of the three-way merge.
  String _baseText = '';
  bool _loading = true;
  bool _hasLoaded = false;
  bool _streamFailed = false;
  SyncStatus _status = SyncStatus.saved;
  bool _dirty = false;
  bool _saving = false;
  bool _saveAgain = false;
  bool _disposed = false;

  bool get loading => _loading;

  /// The note could not be loaded at all (nothing to show yet).
  bool get loadFailed => _streamFailed && !_hasLoaded;

  SyncStatus get status => _status;

  void _subscribe() {
    _subscription?.cancel();
    _subscription = _repository.watch(noteId).listen(_onNote, onError: _onStreamError);
  }

  void _onNote(Note? note) {
    // Our own write echoing back before the server confirms it.
    if (note != null && note.hasPendingWrites && _hasLoaded) return;

    if (_streamFailed) {
      _streamFailed = false;
      if (!_dirty) _status = SyncStatus.saved;
    }

    if (!_hasLoaded) {
      _hasLoaded = true;
      _loading = false;
      if (note != null) {
        editor.text = note.content;
        _baseText = note.content;
      }
      _notify();
      return;
    }

    if (note == null) return;
    final remote = note.content;
    if (remote == _baseText) return;
    final local = editor.text;
    if (remote == local) {
      _baseText = remote;
      return;
    }
    final result = TextMerger.merge(base: _baseText, remote: remote, local: local, selection: editor.selection);
    _baseText = remote;
    if (result.text != local) {
      editor.value = TextEditingValue(text: result.text, selection: result.selection);
    }
    _notify();
  }

  void _onStreamError(Object error) {
    _streamFailed = true;
    _loading = false;
    _status = SyncStatus.error;
    _notify();
  }

  /// Call from the text field's `onChanged`.
  void onEdited() {
    _dirty = true;
    _status = SyncStatus.pending;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, _save);
    _notify();
  }

  /// Retries loading, or saving, after an error.
  void retry() {
    if (_streamFailed) {
      _streamFailed = false;
      _loading = !_hasLoaded;
      _status = _dirty ? SyncStatus.pending : SyncStatus.saved;
      _notify();
      _subscribe();
    } else {
      _save();
    }
  }

  Future<void> _save() async {
    _debounceTimer?.cancel();
    if (_saving) {
      _saveAgain = true;
      return;
    }
    _saving = true;
    _status = SyncStatus.saving;
    _notify();
    final text = editor.text;
    try {
      await _repository.save(noteId, text);
    } catch (_) {
      _saving = false;
      _status = SyncStatus.error;
      _notify();
      return;
    }
    _saving = false;
    if (_disposed) return;
    _baseText = text;
    if (editor.text == text) _dirty = false;
    if (_saveAgain) {
      _saveAgain = false;
      await _save();
      return;
    }
    _status = _dirty ? SyncStatus.pending : SyncStatus.saved;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _debounceTimer?.cancel();
    // Best-effort flush of an edit still waiting for the debounce timer.
    if (_dirty && !_saving) {
      _repository.save(noteId, editor.text).catchError((Object _) {});
    }
    editor.dispose();
    super.dispose();
  }
}
