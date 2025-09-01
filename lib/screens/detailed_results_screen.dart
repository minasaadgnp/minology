// lib/screens/detailed_results_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DetailedResultsScreen extends StatelessWidget {
  final int score;
  final int totalQuestions;
  final List<DocumentSnapshot> questions;
  final Map<String, int> selectedAnswers;

  const DetailedResultsScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.questions,
    required this.selectedAnswers,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = totalQuestions > 0
        ? (score / totalQuestions) * 100
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('النتيجة النهائية'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      // **التعديل هنا**: استخدمنا ListView لجعل كل شيء قابل للتمرير
      body: ListView(
        children: [
          // عرض النسبة المئوية
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: percentage / 100,
                    strokeWidth: 10,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.blue,
                    ),
                  ),
                  Center(
                    child: Text(
                      '${percentage.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // عرض عدد الإجابات الصحيحة والخاطئة
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Chip(
                label: Text('صحيحة: $score'),
                backgroundColor: Colors.green.shade100,
                avatar: const Icon(Icons.check, color: Colors.green),
              ),
              Chip(
                label: Text('خاطئة: ${totalQuestions - score}'),
                backgroundColor: Colors.red.shade100,
                avatar: const Icon(Icons.close, color: Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'مراجعة الإجابات:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(),
          // قائمة الأسئلة للمراجعة
          ListView.builder(
            // **تعديل مهم**: لمنع التعارض بين قائمتي ListView
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final questionDoc = questions[index];
              final questionId = questionDoc.id;
              final questionText = questionDoc['questionText'];
              final options = List<String>.from(questionDoc['options']);
              final correctAnswerIndex = questionDoc['correctAnswerIndex'];
              final explanation =
                  questionDoc['explanation'] ?? 'لا يوجد شرح متاح.';
              final selectedAnswerIndex = selectedAnswers[questionId];
              final bool isCorrect = correctAnswerIndex == selectedAnswerIndex;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ExpansionTile(
                  title: Text(
                    'السؤال ${index + 1}: $questionText',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isCorrect ? Colors.green : Colors.red,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'إجابتك: ${selectedAnswerIndex != null ? options[selectedAnswerIndex] : "لم تجب"}',
                            style: TextStyle(
                              color: isCorrect ? Colors.green : Colors.red,
                            ),
                          ),
                          if (!isCorrect)
                            Text(
                              'الإجابة الصحيحة: ${options[correctAnswerIndex]}',
                              style: const TextStyle(color: Colors.green),
                            ),
                          const Divider(height: 20),
                          const Text(
                            'الشرح:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(explanation),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text('العودة إلى المنهج'),
          ),
        ),
      ),
    );
  }
}
