// lib/screens/create_quiz_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CreateQuizScreen extends StatefulWidget {
  final String classId;
  final String unitId;
  final String lessonId;

  const CreateQuizScreen({
    super.key,
    required this.classId,
    required this.unitId,
    required this.lessonId,
  });

  @override
  State<CreateQuizScreen> createState() => _CreateQuizScreenState();
}

class _CreateQuizScreenState extends State<CreateQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _durationController = TextEditingController();
  bool _isLoading = false;

  Future<void> _createQuiz() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        await FirebaseFirestore.instance
            .collection('Classes')
            .doc(widget.classId)
            .collection('Units')
            .doc(widget.unitId)
            .collection('Lessons')
            .doc(widget.lessonId)
            .collection('Quizzes')
            .add({
              'title': _titleController.text.trim(),
              'durationInMinutes': int.parse(_durationController.text.trim()),
              'questionIds': [], // قائمة فارغة مبدئيًا
              'isLocked': true, // **الإضافة الجديدة هنا**
            });

        if (mounted) {
          Navigator.of(context).pop();
        }
      } catch (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('حدث خطأ: ${e.toString()}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء اختبار جديد'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _createQuiz,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'عنوان الاختبار',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value!.isEmpty ? 'الرجاء إدخال العنوان' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _durationController,
                    decoration: const InputDecoration(
                      labelText: 'مدة الاختبار (بالدقائق)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        value!.isEmpty ? 'الرجاء إدخال المدة' : null,
                  ),
                ],
              ),
            ),
    );
  }
}
