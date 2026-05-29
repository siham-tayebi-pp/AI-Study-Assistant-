import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/note_provider.dart';
import '../widgets/note_card_widget.dart';
import 'add_note_page.dart';

class NotesListPage extends StatelessWidget {
  const NotesListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white, // Fond blanc pour un design épuré
      appBar: AppBar(
        title: const Text("My Notes", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepPurple, // Barre violette comme tes autres pages
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: uid == null
          ? const Center(child: Text("Utilisateur non connecté"))
          : Column(
              children: [
                // Barre de recherche
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search notes...",
                      prefixIcon: const Icon(Icons.search, color: Colors.deepPurple),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.deepPurple.withOpacity(0.05),
                    ),
                  ),
                ),

                // Le bouton "+ New Note"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: () => Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (_) => const AddNotePage())
                      ),
                      child: const Text(
                        "+ New Note", 
                        style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),

                // Liste des notes
                Expanded(
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: context.read<NoteProvider>().getNotesStream(uid),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(child: Text("Aucune note trouvée."));
                      }

                      final notes = snapshot.data!;
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: notes.length,
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          
                          return NoteCardWidget(
                            title: note['title'] ?? 'Sans titre',
                            content: note['content'] ?? '',
                            updatedAt: note['createdAt'] as Timestamp?,
                            
                            // Navigation vers la page d'édition avec la note en paramètre
                            onEdit: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddNotePage(note: note),
                                ),
                              );
                            },
                            
                            // Suppression de la note
                            onDelete: () {
                              context.read<NoteProvider>().deleteNote(
                                uid: uid, 
                                noteId: note['id']
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}