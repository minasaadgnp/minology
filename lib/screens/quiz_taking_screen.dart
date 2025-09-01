// lib/screens/quiz_taking_screen.dart

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'detailed_results_screen.dart';

class QuizTakingScreen extends StatefulWidget {
  final String classId, unitId, lessonId, quizId, quizTitle;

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
  final Map<String, int> _studentAnswers = {};
  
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
    _timer?.cancel();
    int score = 0;
    
    // 1. إنشاء قائمة الإجابات المفصلة
    List<Map<String, dynamic>> detailedAnswers = [];

    for (var question in _questions) {
      final questionId = question.id;
      final correctAnswerIndex = question['correctAnswerIndex'];
      final selectedAnswerIndex = _studentAnswers[questionId];
      final bool isCorrect = correctAnswerIndex == selectedAnswerIndex;

      if (isCorrect) {
        score++;
      }

      detailedAnswers.add({
        'questionId': questionId,
        'selectedAnswerIndex': selectedAnswerIndex,
        'correctAnswerIndex': correctAnswerIndex,
        'isCorrect': isCorrect,
      });
    }

    // 2. حفظ النتيجة مع ورقة الإجابة المفصلة
    final studentId = FirebaseAuth.instance.currentUser?.uid;
    if (studentId != null) {
      await FirebaseFirestore.instance.collection('Results').add({
        'studentId': studentId,
        'quizId': widget.quizId,
        'quizTitle': widget.quizTitle,
        'classId': widget.classId, // إضافة معرف الصف
        'unitId': widget.unitId,   // إضافة معرف الوحدة
        'lessonId': widget.lessonId, // إضافة معرف الدرس
        'score': score,
        'totalQuestions': _questions.length,
        'submittedAt': FieldValue.serverTimestamp(),
        'answers': detailedAnswers, // **الإضافة الجديدة هنا**
      });
    }

    // 3. الانتقال إلى شاشة النتيجة
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DetailedResultsScreen(
            score: score,
            totalQuestions: _questions.length,
            questions: _questions,
            selectedAnswers: _studentAnswers,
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
    
    Widget buildProgressBar() {
       return SingleChildScrollView(
         scrollDirection: Axis.horizontal,
         child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_questions.length, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: index == _currentQuestionIndex ? Colors.blue : Colors.grey[200],
                border: _studentAnswers.containsKey(_questions[index].id) 
                         ? Border.all(color: Colors.blue, width: 2) 
                         : null,
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: index == _currentQuestionIndex ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
            );
          }),
               ),
       );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quizTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined),
                const SizedBox(width: 4),
                Text(timeRemaining, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            buildProgressBar(),
            const SizedBox(height: 24),
            Text(currentQuestion['questionText'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.right),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: options.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: RadioListTile<int>(
                      title: Text(options[index], style: const TextStyle(fontSize: 16)),
                      value: index,
                      groupValue: _studentAnswers[questionId],
                      onChanged: (value) {
                        setState(() {
                          _studentAnswers[questionId] = value!;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.arrow_back_ios),
                label: const Text('السابق'),
                onPressed: _currentQuestionIndex > 0
                    ? () => setState(() => _currentQuestionIndex--)
                    : null,
              ),
              if (_currentQuestionIndex == _questions.length - 1)
                ElevatedButton.icon(
                  onPressed: () {
                     showDialog(context: context, builder: (context) => AlertDialog(
                       title: const Text('تسليم الاختبار'),
                       content: const Text('هل أنت متأكد أنك تريد إنهاء وتسليم الاختبار؟'),
                       actions: [
                         TextButton(onPressed: ()=>Navigator.pop(context), child: const Text('لا')),
                         ElevatedButton(onPressed: _submitQuiz, child: const Text('نعم، قم بالتسليم')),
                       ],
                     ));
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('تسليم الاختبار'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                )
              else 
                 Container(),

              TextButton.icon(
                label: const Text('التالي'),
                icon: const Icon(Icons.arrow_forward_ios),
                onPressed: _currentQuestionIndex < _questions.length - 1
                    ? () => setState(() => _currentQuestionIndex++)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}