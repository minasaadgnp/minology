// lib/screens/quiz_taking_screen.dart

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'results_screen.dart'; // استيراد شاشة النتيجة

class QuizTakingScreen extends StatefulWidget {
  final String classId;
  final String unitId;
  final String lessonId;
  final String quizId;
  final String quizTitle;

  const QuizTakingScreen({
    super.key,
    required this.classId,
    required this.unitId,
    required this.lessonId,
    required this.quizId,
    required this.quizTitle,
  });

  @override
  State<QuizTakingScreen> createState() => _QuizTakingScreenState();
}

class _QuizTakingScreenState extends State<QuizTakingScreen> {
  bool _isLoading = true;
  List<DocumentSnapshot> _questions = [];
  int _currentQuestionIndex = 0;
  final Map<String, int> _selectedAnswers = {};
  
  Timer? _timer;
  int _durationInSeconds = 0;

  @override
  void initState() {
    super.initState();
    _fetchQuizData();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchQuizData() async {
    // ... (هذه الدالة تبقى كما هي بدون تغيير)
    try {
      final quizDoc = await FirebaseFirestore.instance
          .collection('Classes').doc(widget.classId)
          .collection('Units').doc(widget.unitId)
          .collection('Lessons').doc(widget.lessonId)
          .collection('Quizzes').doc(widget.quizId)
          .get();

      if (!quizDoc.exists) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }
      
      final questionIds = List<String>.from(quizDoc.data()?['questionIds'] ?? []);
      final durationInMinutes = quizDoc.data()?['durationInMinutes'] ?? 0;
      _durationInSeconds = durationInMinutes * 60;

      if (questionIds.isNotEmpty) {
        final questionsSnapshot = await FirebaseFirestore.instance
            .collection('Questions')
            .where(FieldPath.documentId, whereIn: questionIds)
            .get();
        _questions = questionsSnapshot.docs;
      }

      if (mounted) {
        setState(() => _isLoading = false);
        _startTimer();
      }
    } catch (e) {
      print("Error fetching questions: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_durationInSeconds == 0) {
        timer.cancel();
        _submitQuiz();
      } else {
        if (mounted) setState(() => _durationInSeconds--);
      }
    });
  }

  // --- **تم تعديل هذه الدالة بالكامل** ---
  Future<void> _submitQuiz() async {
    _timer?.cancel(); // إيقاف المؤقت

    // 1. حساب النتيجة
    int score = 0;
    for (var question in _questions) {
      final questionId = question.id;
      final correctAnswerIndex = question['correctAnswerIndex'];
      final selectedAnswerIndex = _selectedAnswers[questionId];

      if (correctAnswerIndex == selectedAnswerIndex) {
        score++;
      }
    }

    // 2. حفظ النتيجة في Firestore
    final studentId = FirebaseAuth.instance.currentUser?.uid;
    if (studentId != null) {
      await FirebaseFirestore.instance.collection('Results').add({
        'studentId': studentId,
        'quizId': widget.quizId,
        'quizTitle': widget.quizTitle,
        'score': score,
        'totalQuestions': _questions.length,
        'submittedAt': FieldValue.serverTimestamp(),
      });
    }

    // 3. الانتقال إلى شاشة النتيجة
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultsScreen(
            score: score,
            totalQuestions: _questions.length,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... (هذا الجزء يبقى كما هو بدون تغيير)
    if (_isLoading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.quizTitle)),
        body: const Center(child: Text('لا توجد أسئلة في هذا الاختبار.')),
      );
    }

    final currentQuestion = _questions[_currentQuestionIndex];
    final questionId = currentQuestion.id;
    final options = List<String>.from(currentQuestion['options']);
    String timeRemaining = '${(_durationInSeconds ~/ 60).toString().padLeft(2, '0')}:${(_durationInSeconds % 60).toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quizTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(value: (_currentQuestionIndex + 1) / _questions.length),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('السؤال ${_currentQuestionIndex + 1} من ${_questions.length}', style: const TextStyle(fontSize: 16)),
                Text(timeRemaining, style: const TextStyle(fontSize: 16, color: Colors.red, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 20),
            Text(currentQuestion['questionText'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ...List.generate(options.length, (index) {
              return RadioListTile<int>(
                title: Text(options[index]),
                value: index,
                groupValue: _selectedAnswers[questionId],
                onChanged: (value) => setState(() => _selectedAnswers[questionId] = value!),
              );
            }),
            const SizedBox(height: 20),
            if (_currentQuestionIndex == _questions.length - 1)
              ElevatedButton(
                onPressed: _submitQuiz,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 15)),
                child: const Text('تسليم الاختبار', style: TextStyle(fontSize: 18)),
              )
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              icon: const Icon(Icons.arrow_back),
              label: const Text('السابق'),
              onPressed: _currentQuestionIndex > 0 ? () => setState(() => _currentQuestionIndex--) : null,
            ),
            TextButton.icon(
              icon: const Icon(Icons.arrow_forward),
              label: const Text('التالي'),
              onPressed: _currentQuestionIndex < _questions.length - 1 ? () => setState(() => _currentQuestionIndex++) : null,
            ),
          ],
        ),
      ),
    );
  }
}