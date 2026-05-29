import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/note_provider.dart';

class AddNotePage extends StatefulWidget {
  final Map<String, dynamic>? note;

  const AddNotePage({super.key, this.note});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!['title'] ?? '';
      _contentController.text = widget.note!['content'] ?? '';
    }
  }

  // Fonction pour insérer les balises de style
  void _insertText(String text) {
    final textSelection = _contentController.selection;
    final newText = _contentController.text.replaceRange(
      textSelection.start,
      textSelection.end,
      text,
    );
    setState(() {
      _contentController.text = newText;
      _contentController.selection = textSelection.copyWith(
        baseOffset: textSelection.start + text.length,
        extentOffset: textSelection.start + text.length,
      );
    });
  }

  Future<void> _saveNote() async {
    // Fermer le clavier
    FocusScope.of(context).unfocus();

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Le titre ne peut pas être vide")),
      );
      return;
    }

    if (uid == null) return;

    setState(() => _isLoading = true);

    try {
      if (widget.note == null) {
        await context.read<NoteProvider>().addNote(uid: uid, title: title, content: content);
      } else {
        await context.read<NoteProvider>().updateNote(
          uid: uid, 
          noteId: widget.note!['id'], 
          title: title, 
          content: content
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur : $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.note == null ? "Nouvelle Note" : "Modifier la note",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: "Titre",
                border: InputBorder.none,
                hintStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            
            // Barre d'outils pour le style
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.format_bold, color: Colors.deepPurple),
                  onPressed: () => _insertText("**"),
                ),
                IconButton(
                  icon: const Icon(Icons.format_italic, color: Colors.deepPurple),
                  onPressed: () => _insertText("*"),
                ),
                IconButton(
                  icon: const Icon(Icons.format_underline, color: Colors.deepPurple),
                  onPressed: () => _insertText("_"),
                ),
              ],
            ),
            
            Expanded(
              child: TextField(
                controller: _contentController,
                decoration: const InputDecoration(
                  hintText: "Commencer à écrire...",
                  border: InputBorder.none,
                ),
                maxLines: null,
                keyboardType: TextInputType.multiline,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: _isLoading ? null : _saveNote,
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Enregistrer", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}