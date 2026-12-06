import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/note.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String noteId) => _db.collection('notes').doc(noteId);

  Stream<Note?> getNoteStream(String noteId) {
    return _doc(noteId).snapshots().map((s) => s.exists ? Note.fromFirestore(s) : null);
  }

  /// Throws on failure so the UI can show that the note was not saved.
  Future<void> updateNote(String noteId, String content) {
    return _doc(noteId).set(Note.toWriteMap(noteId, content));
  }
}
