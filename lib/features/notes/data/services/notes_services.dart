import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:note_app/features/notes/data/models/note_model.dart';

class NotesServices {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _notesRef(String uid) =>
      _firebaseFirestore.collection('users').doc(uid).collection('notes');

  Future<List<NoteModel>> getNotes(String uid) async {
    final snapshot = await _notesRef(
      uid,
    ).orderBy('createdAt', descending: true).get();
    snapshot.docs.forEach((doc) => print(doc.data()));

    return snapshot.docs
        .map((doc) => NoteModel.fromjson(doc.data(), doc.id))
        .toList();
  }

  Future<void> addNote({
    required String uid,
    required String title,
    required String content,
  }) async {
    final docref = _notesRef(uid).doc();
    final note = NoteModel(
      id: docref.id,
      title: title,
      content: content,
      createdAt: Timestamp.now(),
    );
    await docref.set(note.tojson());
  }

  Future<void> updateNote({
    required String uid,
    required NoteModel note,
  }) async {
    await _notesRef(uid).doc(note.id).update(note.tojson());
  }

  Future<void> deleteNote({required String uid, required String noteId}) async {
    await _notesRef(uid).doc(noteId).delete();
  }
}
