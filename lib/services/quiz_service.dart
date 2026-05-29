import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quiz_question.dart';

class QuizService {
  // Remplace par la clé réelle si elle n'est pas chargée par String.fromEnvironment
  static const String _apiKey = String.fromEnvironment('GROQ_API_KEY');
  static const String _model = 'llama-3.3-70b-versatile';
  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  Future<List<QuizQuestion>> generateQuiz(
    String topic,
    int count,
    String difficulty,
  ) async {
    final prompt =
        '''
    Tu es un expert pédagogique. Génère $count questions de quiz QCM sur le sujet suivant : "$topic".
    La difficulté doit être : $difficulty.
    
    Réponds EXCLUSIVEMENT en format JSON valide.
    Structure attendue :
    {
      "questions": [
        {
          "question": "Texte de la question ?",
          "options": ["Option A", "Option B", "Option C", "Option D"],
          "answer": 0
        }
      ]
    }
    L'index "answer" doit correspondre à l'index de la bonne réponse (0 à 3).
    ''';

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': _model,
        'messages': [
          {
            'role': 'system',
            'content': 'Tu es un générateur de quiz au format JSON.',
          },
          {'role': 'user', 'content': prompt},
        ],
        'response_format': {
          'type': 'json_object',
        }, // Aide Groq à renvoyer du JSON pur
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final content = data['choices'][0]['message']['content'];

      // Conversion de la chaîne JSON en objet
      final Map<String, dynamic> jsonData = json.decode(content);
      final List<dynamic> questionsList = jsonData['questions'];

      return questionsList.map((q) => QuizQuestion.fromJson(q)).toList();
    } else {
      throw Exception(
        'Erreur lors de la génération du quiz : ${response.statusCode}',
      );
    }
  }
}
