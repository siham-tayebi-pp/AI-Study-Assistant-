import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import 'quiz_page.dart';

class GenerateQuizPage extends StatefulWidget {
  const GenerateQuizPage({super.key});

  @override
  State<GenerateQuizPage> createState() => _GenerateQuizPageState();
}

class _GenerateQuizPageState extends State<GenerateQuizPage> {
  final _topicController = TextEditingController();
  final _numberController = TextEditingController(text: "5"); // Réduit par défaut pour tester plus vite
  String _difficulty = "Medium";
  bool _isLoading = false; // Variable ajoutée pour le chargement

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Generate Quiz", style: TextStyle(color: Colors.white,)),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Topic", style: TextStyle(fontWeight: FontWeight.bold)),
            TextField(controller: _topicController, decoration: const InputDecoration(border: OutlineInputBorder())),
            
            const SizedBox(height: 20),
            const Text("Number of Questions", style: TextStyle(fontWeight: FontWeight.bold)),
            TextField(controller: _numberController, keyboardType: TextInputType.number, decoration: const InputDecoration(border: OutlineInputBorder())),
            
            const SizedBox(height: 20),
            const Text("Difficulty", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: _difficulty,
              items: ["Easy", "Medium", "Hard"].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
              onChanged: (val) => setState(() => _difficulty = val!),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                onPressed: _isLoading ? null : () async {
                  // Récupération du provider
                  final provider = context.read<QuizProvider>();
                  
                  // Affiche l'indicateur de chargement
                  setState(() => _isLoading = true);
                  
                  try {
                    await provider.loadQuiz(
                      _topicController.text,
                      int.parse(_numberController.text),
                      _difficulty,
                    );
                    
                    if (mounted) {
                      // Si des questions ont bien été générées, on navigue
                      if (provider.questions.isNotEmpty) {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizPage()));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Aucune question générée.")));
                      }
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur : $e")));
                    }
                  } finally {
                    if (mounted) setState(() => _isLoading = false);
                  }
                },
                child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Generate Quiz ✨", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}