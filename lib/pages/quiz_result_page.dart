import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';

class QuizResultPage extends StatelessWidget {
  const QuizResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    // On utilise watch pour que la page puisse se mettre à jour si nécessaire, 
    // ou read si on veut juste lire la valeur finale.
    final provider = context.watch<QuizProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("Résultats"),
        automaticallyImplyLeading: false, // Empêche de revenir en arrière pendant les résultats
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events, size: 80, color: Colors.orange),
            const SizedBox(height: 20),
            const Text(
              "Quiz Terminé !", 
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 10),
            Text(
              "Ton score : ${provider.score} / ${provider.questions.length}",
              style: const TextStyle(fontSize: 20)
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                provider.resetQuiz();
                Navigator.pop(context); // Ferme la page Quiz
              },
              child: const Text("Retourner au menu"),
            ),
          ],
        ),
      ),
    );
  }
}