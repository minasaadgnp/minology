// lib/screens/active_quizzes_view.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'quiz_taking_screen.dart';

class ActiveQuizzesView extends StatelessWidget {
  final String classId;

  const ActiveQuizzesView({super.key, required this.classId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collectionGroup('Quizzes')
          .where('isLocked', isEqualTo: false)
          // **الإضافة الجديدة هنا**
          // أضفنا الترتيب ليتطابق مع الفهرس
          .orderBy('createdAt', descending: true) // لعرض الأحدث أولاً
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          // طباعة الخطأ لمساعدتنا في التشخيص إذا استمرت المشكلة
          print("Error fetching active quizzes: ${snapshot.error}");
          return const Center(child: Text('حدث خطأ في جلب الاختبارات'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('لا توجد اختبارات نشطة حاليًا.'));
        }

        final allActiveQuizzes = snapshot.data!.docs;
        final studentQuizzes = allActiveQuizzes.where((quiz) {
          final pathSegments = quiz.reference.path.split('/');
          if (pathSegments.length > 2 && pathSegments[0] == 'Classes') {
            return pathSegments[1] == classId;
          }
          return false;
        }).toList();
        
        if (studentQuizzes.isEmpty) {
          return const Center(child: Text('لا توجد اختبارات نشطة لصفك حاليًا.'));
        }

        return ListView.builder(
          itemCount: studentQuizzes.length,
          itemBuilder: (context, index) {
            final quizDoc = studentQuizzes[index];
            final data = quizDoc.data() as Map<String, dynamic>;
            
            final pathSegments = quizDoc.reference.path.split('/');
            final unitId = pathSegments[3];
            final lessonId = pathSegments[5];

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: ListTile(
                leading: const Icon(Icons.play_circle_outline, color: Colors.green),
                title: Text(data['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('عدد الأسئلة: ${(data['questionIds'] as List).length}'),
                trailing: const Text('ابدأ', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizTakingScreen(
                        classId: classId,
                        unitId: unitId,
                        lessonId: lessonId,
                        quizId: quizDoc.id,
                        quizTitle: data['title'],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}