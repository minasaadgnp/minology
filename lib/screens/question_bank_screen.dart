import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'add_question_screen.dart'; // سنقوم بإنشاء هذا الملف في الخطوة التالية

class QuestionBankScreen extends StatefulWidget {
  const QuestionBankScreen({super.key});

  @override
  State<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends State<QuestionBankScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        // الاستماع إلى مجموعة الأسئلة
        stream: _firestore.collection('Questions').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('لا توجد أسئلة بعد. أضف سؤالاً جديدًا!'),
            );
          }
          if (snapshot.hasError) {
            return const Center(child: Text('حدث خطأ ما.'));
          }

          final questions = snapshot.data!.docs;

          return ListView.builder(
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final questionDoc = questions[index];
              final questionText =
                  questionDoc['questionText'] ?? 'لا يوجد نص للسؤال';
              // سنعرض فقط نص السؤال حاليًا للتبسيط
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(questionText),
                  trailing: const Icon(Icons.edit),
                  onTap: () {
                    // TODO: الانتقال إلى شاشة تعديل السؤال
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // الانتقال إلى شاشة إضافة سؤال جديد
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddQuestionScreen()),
          );
        },
        tooltip: 'إضافة سؤال جديد',
        child: const Icon(Icons.add),
      ),
    );
  }
}
