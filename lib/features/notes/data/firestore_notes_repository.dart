import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:open_note/features/notes/data/note.dart';
import 'package:open_note/features/notes/data/notes_repository.dart';

class FirestoreNotesRepository implements NotesRepository {
  FirestoreNotesRepository({FirebaseFirestore? firestore}) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String noteId) => _db.collection('notes').doc(noteId);

  @override
  Stream<Note?> watch(String noteId) {
    return _doc(noteId).snapshots().map((s) => s.exists ? Note.fromFirestore(s) : null);
  }

  @override
  Future<void> save(String noteId, String content) {
    return _doc(noteId).set(Note.toWriteMap(noteId, content));
  }
}
