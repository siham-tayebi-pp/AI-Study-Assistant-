import 'package:flutter/material.dart';
import '../models/quiz_question.dart';
import '../services/quiz_service.dart';

class QuizProvider extends ChangeNotifier {
  final QuizService _quizService = QuizService();

  List<QuizQuestion> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  bool _isLoading = false;

  // Getters
  List<QuizQuestion> get questions => _questions;
  int get currentIndex => _currentIndex;
  int get score => _score;
  bool get isLoading => _isLoading;
  bool get isFinished => _questions.isNotEmpty && _currentIndex >= _questions.length;

  Future<void> loadQuiz(String topic, int count, String difficulty) async {
    _isLoading = true;
    _currentIndex = 0;
    _score = 0;
    notifyListeners();

    try {
      _questions = await _quizService.generateQuiz(topic, count, difficulty);
    } catch (e) {
      _questions = [];
      debugPrint("Erreur provider : $e");
      // Tu pourrais ajouter un flag _error ici pour afficher une alerte à l'utilisateur
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void answerQuestion(int selectedIndex) {
    // Sécurité : empêche de répondre si le quiz est déjà fini ou vide
    if (_currentIndex >= _questions.length) return;

    // Assure-toi ici que 'correctIndex' correspond au champ dans ton modèle
    if (selectedIndex == _questions[_currentIndex].correctIndex) {
      _score++;
    }
    _currentIndex++;
    notifyListeners();
  }

  void resetQuiz() {
    _currentIndex = 0;
    _score = 0;
    notifyListeners();
  }
}