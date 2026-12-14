import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';

/// Abstraction over note persistence so tests can substitute an in-memory service.
abstract class NoteService {
  Stream<List<NoteModel>> watchNotes();
  Future<List<NoteModel>> fetchNotes();
  Future<String> createNote(NoteModel note);
  Future<void> updateNote(NoteModel note);
  Future<void> deleteNote(String id);
}

/// Cloud Firestore implementation backed by the `Notes` collection.
class FirestoreNoteService implements NoteService {
  FirestoreNoteService({this._firestore});

  final FirebaseFirestore? _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      (_firestore ?? FirebaseFirestore.instance).collection('Notes');

  @override
  Stream<List<NoteModel>> watchNotes() {
    return _collection.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => NoteModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Future<List<NoteModel>> fetchNotes() async {
    final snapshot = await _collection.get();
    return snapshot.docs
        .map((doc) => NoteModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<String> createNote(NoteModel note) async {
    final docRef = await _collection.add(note.toMap());
    return docRef.id;
  }

  @override
  Future<void> updateNote(NoteModel note) async {
    await _collection.doc(note.id).update(note.toMap());
  }

  @override
  Future<void> deleteNote(String id) async {
    await _collection.doc(id).delete();
  }
}
