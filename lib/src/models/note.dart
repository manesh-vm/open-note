import 'package:cloud_firestore/cloud_firestore.dart';

class Note {
  static const int maxContentLength = 100000;

  final String noteId;
  final String content;
  final DateTime updatedOn;

  const Note({required this.noteId, required this.content, required this.updatedOn});

  factory Note.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? const {};
    return Note(
      noteId: data['noteId'] as String? ?? doc.id,
      content: data['content'] as String? ?? '',
      // Null while a local write awaits its server timestamp.
      updatedOn: (data['updatedOn'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Fields written to Firestore. Must match the schema in `firestore.rules`.
  static Map<String, dynamic> toWriteMap(String noteId, String content) {
    return {
      'noteId': noteId,
      'content': content,
      'updatedOn': FieldValue.serverTimestamp(),
    };
  }
}
