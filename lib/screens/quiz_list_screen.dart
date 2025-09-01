// lib/screens/quiz_list_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'create_quiz_screen.dart';
import 'select_questions_screen.dart'; // استيراد الشاشة الجديدة

class QuizListScreen extends StatefulWidget {
  final String classId;
  final String unitId;
  final String lessonId;
  final String lessonName;

  const QuizListScreen({
    super.key,
    required this.classId,
    required this.unitId,
    required this.lessonId,
    required this.lessonName,
  });

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lessonName),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('Classes').doc(widget.classId)
            .collection('Units').doc(widget.unitId)
            .collection('Lessons').doc(widget.lessonId)
            .collection('Quizzes')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('لا توجد اختبارات. أضف اختبارًا جديدًا!'));
          }
          final quizzes = snapshot.data!.docs;
          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quizDoc = quizzes[index];
              final quizId = quizDoc.id;
              final questionCount = (quizDoc['questionIds'] as List).length;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(quizDoc['title']),
                  subtitle: Text('عدد الأسئلة: $questionCount'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  // **التعديل هنا**
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SelectQuestionsScreen(
                          classId: widget.classId,
                          unitId: widget.unitId,
                          lessonId: widget.lessonId,
                          quizId: quizId,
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateQuizScreen(
                classId: widget.classId,
                unitId: widget.unitId,
                lessonId: widget.lessonId,
              ),
            ),
          );
        },
        tooltip: 'إنشاء اختبار',
        child: const Icon(Icons.add),
      ),
    );
  }
}