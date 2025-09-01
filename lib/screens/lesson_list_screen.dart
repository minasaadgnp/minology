// lib/screens/lesson_list_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'quiz_list_screen.dart'; // استيراد شاشة الاختبارات الجديدة

class LessonListScreen extends StatefulWidget {
  final String classId;
  final String unitId;
  final String unitName;

  const LessonListScreen({
    super.key,
    required this.classId,
    required this.unitId,
    required this.unitName,
  });

  @override
  State<LessonListScreen> createState() => _LessonListScreenState();
}

class _LessonListScreenState extends State<LessonListScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _lessonNameController = TextEditingController();

  void _showAddLessonDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة درس جديد'),
          content: TextField(
            controller: _lessonNameController,
            autofocus: true,
            decoration: const InputDecoration(hintText: "اسم الدرس"),
          ),
          actions: [
            TextButton(
              child: const Text('إلغاء'),
              onPressed: () {
                _lessonNameController.clear();
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: const Text('إضافة'),
              onPressed: () {
                if (_lessonNameController.text.isNotEmpty) {
                  _firestore
                      .collection('Classes').doc(widget.classId)
                      .collection('Units').doc(widget.unitId)
                      .collection('Lessons')
                      .add({'name': _lessonNameController.text.trim()});
                  _lessonNameController.clear();
                  Navigator.of(context).pop();
                }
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
      appBar: AppBar(
        title: Text(widget.unitName),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('Classes').doc(widget.classId)
            .collection('Units').doc(widget.unitId)
            .collection('Lessons')
            .orderBy('name')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('لا توجد دروس. أضف درسًا جديدًا!'));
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
                        builder: (context) => QuizListScreen(
                          classId: widget.classId,
                          unitId: widget.unitId,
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
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddLessonDialog,
        tooltip: 'إضافة درس',
        child: const Icon(Icons.add),
      ),
    );
  }
}