// lib/screens/quiz_results_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../widgets/student_name_widget.dart'; // استيراد الويدجت المساعد

class QuizResultsScreen extends StatelessWidget {
  final String quizId;
  final String quizTitle;

  const QuizResultsScreen({
    super.key,
    required this.quizId,
    required this.quizTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('نتائج: $quizTitle')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Results')
            .where('quizId', isEqualTo: quizId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('لم يقم أي طالب بحل هذا الاختبار بعد.'),
            );
          }
          final results = snapshot.data!.docs;

          return ListView.builder(
            itemCount: results.length,
            itemBuilder: (context, index) {
              final resultDoc = results[index];
              final studentId = resultDoc['studentId'];
              final score = resultDoc['score'];
              final totalQuestions = resultDoc['totalQuestions'];

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  // هنا نستخدم الويدجت المساعد لعرض اسم الطالب
                  title: StudentNameWidget(studentId: studentId),
                  trailing: Text(
                    '$score / $totalQuestions',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
