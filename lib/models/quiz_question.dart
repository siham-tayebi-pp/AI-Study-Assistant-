class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  /// Transforme un objet JSON (reçu de l'API) en instance de QuizQuestion
  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'] ?? 'Question sans texte',
      // On s'assure que les options sont bien une liste de String
      options: List<String>.from(json['options'] ?? []),
      // On récupère l'index de la bonne réponse
      correctIndex: json['answer'] ?? 0,
    );
  }

  /// Utile si tu veux envoyer une question à une autre partie de l'app
  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'answer': correctIndex,
    };
  }
}