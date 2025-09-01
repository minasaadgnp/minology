// lib/screens/quiz_list_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'create_quiz_screen.dart';
import 'select_questions_screen.dart';
import 'quiz_results_screen.dart';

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

  // --- **دالة جديدة لتأكيد حذف الاختبار** ---
  Future<void> _showDeleteQuizConfirmationDialog(
    String quizId,
    String quizTitle,
  ) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد أنك تريد حذف اختبار "$quizTitle"؟'),
          actions: [
            TextButton(
              child: const Text('إلغاء'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('حذف'),
              onPressed: () async {
                await _firestore
                    .collection('Classes')
                    .doc(widget.classId)
                    .collection('Units')
                    .doc(widget.unitId)
                    .collection('Lessons')
                    .doc(widget.lessonId)
                    .collection('Quizzes')
                    .doc(quizId)
                    .delete();
                if (mounted) Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lessonName)),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('Classes')
            .doc(widget.classId)
            .collection('Units')
            .doc(widget.unitId)
            .collection('Lessons')
            .doc(widget.lessonId)
            .collection('Quizzes')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('لا توجد اختبارات. أضف اختبارًا جديدًا!'),
            );
          }
          final quizzes = snapshot.data!.docs;
          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quizDoc = quizzes[index];
              final data = quizDoc.data() as Map<String, dynamic>;
              final quizId = quizDoc.id;
              final quizTitle = data['title'] ?? 'بلا عنوان';
              final questionCount = (data['questionIds'] as List).length;
              final isLocked = data['isLocked'] ?? true;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(
                    quizTitle,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('عدد الأسئلة: $questionCount'),
                  trailing: Switch(
                    value: !isLocked,
                    onChanged: (value) {
                      _firestore
                          .collection('Classes')
                          .doc(widget.classId)
                          .collection('Units')
                          .doc(widget.unitId)
                          .collection('Lessons')
                          .doc(widget.lessonId)
                          .collection('Quizzes')
                          .doc(quizId)
                          .update({'isLocked': !isLocked});
                    },
                    activeColor: Colors.green,
                  ),
                  onTap: () {
                    // **تم تعديل هذه القائمة المنبثقة**
                    showMenu<String>(
                      context: context,
                      position: const RelativeRect.fromLTRB(100, 200, 0, 0),
                      items: [
                        const PopupMenuItem<String>(
                          value: 'view_results',
                          child: ListTile(
                            leading: Icon(Icons.bar_chart),
                            title: Text('عرض النتائج'),
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'edit_questions',
                          child: ListTile(
                            leading: Icon(Icons.edit),
                            title: Text('تعديل الأسئلة'),
                          ),
                        ),
                        const PopupMenuDivider(), // فاصل
                        const PopupMenuItem<String>(
                          value: 'delete_quiz',
                          child: ListTile(
                            leading: Icon(Icons.delete, color: Colors.red),
                            title: Text(
                              'حذف الاختبار',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ),
                      ],
                    ).then((value) {
                      if (value == 'edit_questions') {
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
                      } else if (value == 'view_results') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => QuizResultsScreen(
                              quizId: quizId,
                              quizTitle: quizTitle,
                            ),
                          ),
                        );
                      } else if (value == 'delete_quiz') {
                        // استدعاء دالة تأكيد الحذف
                        _showDeleteQuizConfirmationDialog(quizId, quizTitle);
                      }
                    });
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
