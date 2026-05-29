import 'package:flutter/material.dart';
import '../services/firestore.service.dart';
import '../models/note.model.dart'; 

class NoteProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // On garde une liste locale pour faciliter l'accès si besoin
  List<NoteModel> _notes = [];
  List<NoteModel> get notes => _notes;

  // On expose le stream pour le StreamBuilder dans l'UI
  Stream<List<Map<String, dynamic>>> getNotesStream(String uid) {
    return _firestoreService.notesStream(uid);
  }

  Future<void> addNote({
    required String uid,
    required String title,
    required String content,
  }) async {
    await _firestoreService.saveNote(
      uid: uid,
      title: title,
      content: content,
    );
    notifyListeners(); // Informe l'UI qu'une note a été ajoutée
  }

  // NOUVELLE MÉTHODE AJOUTÉE ICI POUR LA MODIFICATION
  Future<void> updateNote({
    required String uid,
    required String noteId,
    required String title,
    required String content,
  }) async {
    await _firestoreService.updateNote(
      uid: uid,
      noteId: noteId,
      title: title,
      content: content,
    );
    notifyListeners(); // Informe l'UI qu'une note a été modifiée
  }

  Future<void> deleteNote({
    required String uid,
    required String noteId,
  }) async {
    await _firestoreService.deleteNote(uid, noteId);
    notifyListeners(); // Informe l'UI qu'une note a été supprimée
  }
}