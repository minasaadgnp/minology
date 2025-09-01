// lib/screens/lesson_list_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'quiz_list_screen.dart';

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

  Future<void> _showDeleteLessonConfirmationDialog(
    String lessonId,
    String lessonName,
  ) async {
    // ... (هذه الدالة تبقى كما هي)
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد أنك تريد حذف درس "$lessonName"؟'),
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
                    .doc(lessonId)
                    .delete();
                if (mounted) Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showAddLessonDialog() {
    // ... (هذه الدالة تبقى كما هي ما عدا جزء الإضافة)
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
                  // **التعديل هنا**: إضافة الطابع الزمني
                  _firestore
                      .collection('Classes')
                      .doc(widget.classId)
                      .collection('Units')
                      .doc(widget.unitId)
                      .collection('Lessons')
                      .add({
                        'name': _lessonNameController.text.trim(),
                        'createdAt':
                            FieldValue.serverTimestamp(), // إضافة وقت الإنشاء
                      });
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
      appBar: AppBar(title: Text(widget.unitName)),
      body: StreamBuilder<QuerySnapshot>(
        // **التعديل هنا**: الترتيب حسب وقت الإنشاء
        stream: _firestore
            .collection('Classes')
            .doc(widget.classId)
            .collection('Units')
            .doc(widget.unitId)
            .collection('Lessons')
            .orderBy('createdAt', descending: false)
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
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _showDeleteLessonConfirmationDialog(
                            lessonId,
                            lessonName,
                          );
                        },
                      ),
                      const Icon(Icons.arrow_forward_ios),
                    ],
                  ),
                  onTap: () {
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
