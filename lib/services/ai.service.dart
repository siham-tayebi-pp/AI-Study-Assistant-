import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/message.model.dart';

class AiService {
  static const String _apiKey = String.fromEnvironment('GROQ_API_KEY');  static const String _model  = 'llama-3.3-70b-versatile'; // rapide + gratuit
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  // Groq est compatible API OpenAI — même structure qu'OpenAI, juste l'URL change
  static const String _systemPrompt = '''
Tu es un assistant académique intelligent qui aide les étudiants.
Tu expliques les concepts clairement, tu aides à résoudre des exercices
étape par étape, et tu encourages la compréhension profonde.
Réponds toujours en français sauf si l'étudiant écrit dans une autre langue.
''';

  Future<String> sendMessage(List<MessageModel> history, String newMessage) async {
    final messages = <Map<String, String>>[
      // System prompt dans messages[], comme OpenAI
      {'role': 'system', 'content': _systemPrompt},

      // Historique
      ...history.map((m) => {
        'role':    m.isUser ? 'user' : 'assistant', // "assistant", pas "model"
        'content': m.content,
      }),

      // Nouveau message
      {'role': 'user', 'content': newMessage},
    ];

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type':  'application/json',
        'Authorization': 'Bearer $_apiKey', // Groq = header Bearer, comme OpenAI
      },
      body: jsonEncode({
        'model':       _model,
        'messages':    messages,
        'max_tokens':  1000,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      // Même chemin de réponse qu'OpenAI
      return data['choices'][0]['message']['content'].toString().trim();
    } else {
      final error = jsonDecode(response.body);
      final message = error['error']?['message'] ?? 'Erreur inconnue';
      throw Exception('Erreur Groq (${response.statusCode}): $message');
    }
  }
}