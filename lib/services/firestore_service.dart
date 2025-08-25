import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_sample/features/home/model/note_model.dart';

class FirestoreService {
  static final CollectionReference _notesCollection = FirebaseFirestore.instance
      .collection('notes');

  // create a new note
  static Future<void> createNote(NoteModel note) async {
    await _notesCollection.add(note.toMap());
  }

  // read all notes
  static Stream<List<NoteModel>> getNotes() {
    return _notesCollection
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((event) {
          return event.docs.map((e) => NoteModel.fromFirestore(e)).toList();
        });
  }

  // edit a note
  static Future<void> updateNote(String id, NoteModel note) async {
    await _notesCollection.doc(id).update(note.toMap());
  }

  // delete a note
  static Future<void> deleteNote(String id) async {
    await _notesCollection.doc(id).delete();
  }
}
