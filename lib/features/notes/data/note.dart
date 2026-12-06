import 'package:cloud_firestore/cloud_firestore.dart';

/// A shared note as stored in Firestore (`notes/{noteId}`).
class Note {
  const Note({required this.noteId, required this.content, required this.updatedOn, this.hasPendingWrites = false});

  /// Longest note the app accepts (the Firestore rules allow more to leave room for multi-byte text).
  static const int maxContentLength = 100000;

  final String noteId;
  final String content;
  final DateTime updatedOn;

  /// True when this snapshot is the local echo of a write the server has not confirmed yet.
  final bool hasPendingWrites;

  factory Note.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Note(
      noteId: data['noteId'] as String? ?? doc.id,
      content: data['content'] as String? ?? '',
      // Null while a local write awaits its server timestamp.
      updatedOn: (data['updatedOn'] as Timestamp?)?.toDate() ?? DateTime.now(),
      hasPendingWrites: doc.metadata.hasPendingWrites,
    );
  }

  /// The exact field set `firestore.rules` accepts.
  static Map<String, dynamic> toWriteMap(String noteId, String content) {
    return {'noteId': noteId, 'content': content, 'updatedOn': FieldValue.serverTimestamp()};
  }
}
