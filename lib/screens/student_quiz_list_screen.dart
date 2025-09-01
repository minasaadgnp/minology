// lib/screens/student_quiz_list_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'quiz_taking_screen.dart'; // استيراد الشاشة الجديدة

class StudentQuizListScreen extends StatelessWidget {
  final String classId;
  final String unitId;
  final String lessonId;
  final String lessonName;

  const StudentQuizListScreen({
    super.key,
    required this.classId,
    required this.unitId,
    required this.lessonId,
    required this.lessonName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(lessonName),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Classes').doc(classId)
            .collection('Units').doc(unitId)
            .collection('Lessons').doc(lessonId)
            .collection('Quizzes')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('لا توجد اختبارات متاحة لهذا الدرس بعد.'));
          }
          final quizzes = snapshot.data!.docs;
          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quizDoc = quizzes[index];
              final quizId = quizDoc.id;
              final quizTitle = quizDoc['title'];
              final questionCount = (quizDoc['questionIds'] as List).length;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  leading: const Icon(Icons.assignment_turned_in_outlined),
                  title: Text(quizTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('عدد الأسئلة: $questionCount'),
                  trailing: const Text('ابدأ', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                  onTap: () {
                    // **التعديل هنا**
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => QuizTakingScreen(
                          classId: classId,
                          unitId: unitId,
                          lessonId: lessonId,
                          quizId: quizId,
                          quizTitle: quizTitle,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}