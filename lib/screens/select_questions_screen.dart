// lib/screens/select_questions_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SelectQuestionsScreen extends StatefulWidget {
  final String classId;
  final String unitId;
  final String lessonId;
  final String quizId;

  const SelectQuestionsScreen({
    super.key,
    required this.classId,
    required this.unitId,
    required this.lessonId,
    required this.quizId,
  });

  @override
  State<SelectQuestionsScreen> createState() => _SelectQuestionsScreenState();
}

class _SelectQuestionsScreenState extends State<SelectQuestionsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // قائمة لتخزين معرفات الأسئلة المختارة
  final List<String> _selectedQuestionIds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  // دالة لجلب البيانات الأولية (كل الأسئلة + الأسئلة المختارة حاليًا)
  Future<void> _loadInitialData() async {
    // جلب الأسئلة المختارة مسبقًا في هذا الاختبار
    final quizDoc = await _firestore
        .collection('Classes')
        .doc(widget.classId)
        .collection('Units')
        .doc(widget.unitId)
        .collection('Lessons')
        .doc(widget.lessonId)
        .collection('Quizzes')
        .doc(widget.quizId)
        .get();

    final existingIds = List<String>.from(quizDoc.data()?['questionIds'] ?? []);

    setState(() {
      _selectedQuestionIds.addAll(existingIds);
      _isLoading = false;
    });
  }

  // دالة لحفظ التغييرات
  Future<void> _saveSelectedQuestions() async {
    setState(() => _isLoading = true);
    try {
      await _firestore
          .collection('Classes')
          .doc(widget.classId)
          .collection('Units')
          .doc(widget.unitId)
          .collection('Lessons')
          .doc(widget.lessonId)
          .collection('Quizzes')
          .doc(widget.quizId)
          .update({'questionIds': _selectedQuestionIds});

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ الأسئلة بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اختر أسئلة للاختبار'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSelectedQuestions,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('Questions').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());

                final allQuestions = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: allQuestions.length,
                  itemBuilder: (context, index) {
                    final questionDoc = allQuestions[index];
                    final questionId = questionDoc.id;
                    final isSelected = _selectedQuestionIds.contains(
                      questionId,
                    );

                    return CheckboxListTile(
                      title: Text(questionDoc['questionText']),
                      value: isSelected,
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            _selectedQuestionIds.add(questionId);
                          } else {
                            _selectedQuestionIds.remove(questionId);
                          }
                        });
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}
