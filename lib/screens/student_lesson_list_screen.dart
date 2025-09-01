// lib/screens/student_lesson_list_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'student_quiz_list_screen.dart'; // استيراد الشاشة الجديدة

class StudentLessonListScreen extends StatelessWidget {
  final String classId;
  final String unitId;
  final String unitName;

  const StudentLessonListScreen({
    super.key,
    required this.classId,
    required this.unitId,
    required this.unitName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(unitName)),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Classes')
            .doc(classId)
            .collection('Units')
            .doc(unitId)
            .collection('Lessons')
            .orderBy('name')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('لا توجد دروس متاحة في هذه الوحدة بعد.'),
            );
          }
          final lessons = snapshot.data!.docs;
          return ListView.builder(
            itemCount: lessons.length,
            itemBuilder: (context, index) {
              final lessonDoc = lessons[index];
              final lessonName = lessonDoc['name'];
              final lessonId = lessonDoc.id;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(lessonName),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // **التعديل هنا**
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => StudentQuizListScreen(
                          classId: classId,
                          unitId: unitId,
                          lessonId: lessonId,
                          lessonName: lessonName,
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
