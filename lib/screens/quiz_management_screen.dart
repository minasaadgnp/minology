// lib/screens/quiz_management_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class QuizManagementScreen extends StatelessWidget {
  const QuizManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        // This stream shows ALL quizzes from ALL lessons, which is good for an overview
        stream: FirebaseFirestore.instance
            .collectionGroup('Quizzes')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('لا توجد اختبارات. قم بإنشاء اختبار جديد!'),
            );
          }
          if (snapshot.hasError) {
            return const Center(child: Text('حدث خطأ ما.'));
          }

          final quizzes = snapshot.data!.docs;

          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quizDoc = quizzes[index];
              // Note: We don't have assignedClassName in the new structure, so we build the title differently.
              // We'll fix this data structure later if needed.
              final title = quizDoc['title'] ?? 'بلا عنوان';
              final questionCount = (quizDoc['questionIds'] as List).length;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('عدد الأسئلة: $questionCount'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // TODO: Navigate to edit quiz screen
                  },
                ),
              );
            },
          );
        },
      ),
      // The FloatingActionButton has been removed from this screen.
    );
  }
}
