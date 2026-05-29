import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String title;
  final String content;
  final Timestamp createdAt; // Ajout du timestamp

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  // Pour créer un objet NoteModel à partir des données Firestore
  factory NoteModel.fromMap(Map<String, dynamic> map, String documentId) {
    return NoteModel(
      id: documentId, // On récupère l'ID du document Firestore
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }

  // Pour convertir l'objet en Map avant de l'envoyer vers Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'createdAt': createdAt,
    };
  }
}