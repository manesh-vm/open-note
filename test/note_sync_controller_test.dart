import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_note/features/notes/application/note_sync_controller.dart';

import 'support/fake_notes_repository.dart';

const id = 'mynote';

void main() {
  late FakeNotesRepository repo;

  setUp(() => repo = FakeNotesRepository());

  void edit(NoteSyncController c, String text) {
    c.editor.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    c.onEdited();
  }

  group('NoteSyncController', () {
    test('loads an existing note into the editor', () {
      fakeAsync((async) {
        final c = NoteSyncController(repository: repo, noteId: id);
        expect(c.loading, isTrue);
        repo.emit(id, 'saved text');
        async.flushMicrotasks();
        expect(c.loading, isFalse);
        expect(c.editor.text, 'saved text');
        expect(c.status, SyncStatus.saved);
        c.dispose();
      });
    });

    test('a note that does not exist yet starts empty', () {
      fakeAsync((async) {
        final c = NoteSyncController(repository: repo, noteId: id);
        repo.emit(id, null);
        async.flushMicrotasks();
        expect(c.loading, isFalse);
        expect(c.editor.text, isEmpty);
        c.dispose();
      });
    });

    test('saves once, after the debounce, with the latest text', () {
      fakeAsync((async) {
        final c = NoteSyncController(repository: repo, noteId: id);
        repo.emit(id, null);
        async.flushMicrotasks();

        edit(c, 'a');
        async.elapse(const Duration(seconds: 2));
        edit(c, 'ab');
        expect(c.status, SyncStatus.pending);
        async.elapse(const Duration(seconds: 2));
        expect(repo.saved, isEmpty, reason: 'timer restarted by the second edit');
        async.elapse(const Duration(seconds: 2));
        async.flushMicrotasks();

        expect(repo.saved, [(id, 'ab')]);
        expect(c.status, SyncStatus.saved);
        c.dispose();
      });
    });

    test('a failed save shows an error and retry saves again', () {
      fakeAsync((async) {
        final c = NoteSyncController(repository: repo, noteId: id);
        repo.emit(id, null);
        async.flushMicrotasks();

        repo.saveError = Exception('permission-denied');
        edit(c, 'text');
        async.elapse(const Duration(seconds: 3));
        async.flushMicrotasks();
        expect(c.status, SyncStatus.error);
        expect(repo.saved, isEmpty);

        repo.saveError = null;
        c.retry();
        async.flushMicrotasks();
        expect(c.status, SyncStatus.saved);
        expect(repo.saved, [(id, 'text')]);
        c.dispose();
      });
    });

    test('merges a remote edit into what the user is typing', () {
      fakeAsync((async) {
        final c = NoteSyncController(repository: repo, noteId: id);
        repo.emit(id, 'hello world');
        async.flushMicrotasks();

        edit(c, 'hello world, local');
        repo.emit(id, 'hello brave world');
        async.flushMicrotasks();

        expect(c.editor.text, 'hello brave world, local');
        expect(c.status, SyncStatus.pending, reason: 'local edit is still unsaved');
        c.dispose();
      });
    });

    test('ignores the echo of its own pending write', () {
      fakeAsync((async) {
        final c = NoteSyncController(repository: repo, noteId: id);
        repo.emit(id, 'one');
        async.flushMicrotasks();

        edit(c, 'one two');
        repo.emit(id, 'one', hasPendingWrites: true);
        async.flushMicrotasks();

        expect(c.editor.text, 'one two');
        c.dispose();
      });
    });

    test('reports a load failure and recovers on retry', () {
      fakeAsync((async) {
        final c = NoteSyncController(repository: repo, noteId: id);
        repo.emitError(id, Exception('offline'));
        async.flushMicrotasks();
        expect(c.loadFailed, isTrue);
        expect(c.loading, isFalse);

        c.retry();
        expect(c.loading, isTrue);
        repo.emit(id, 'back online');
        async.flushMicrotasks();
        expect(c.loadFailed, isFalse);
        expect(c.editor.text, 'back online');
        c.dispose();
      });
    });

    test('flushes an unsaved edit when disposed', () {
      fakeAsync((async) {
        final c = NoteSyncController(repository: repo, noteId: id);
        repo.emit(id, null);
        async.flushMicrotasks();

        edit(c, 'leaving early');
        c.dispose();
        async.flushMicrotasks();

        expect(repo.saved, [(id, 'leaving early')]);
      });
    });

    test('does not save on dispose when nothing changed', () {
      fakeAsync((async) {
        final c = NoteSyncController(repository: repo, noteId: id);
        repo.emit(id, 'same');
        async.flushMicrotasks();
        c.dispose();
        async.flushMicrotasks();
        expect(repo.saved, isEmpty);
      });
    });
  });
}
