// lib/screens/curriculum_view.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'lesson_list_screen.dart';

class CurriculumView extends StatefulWidget {
  final String classId;
  const CurriculumView({super.key, required this.classId});

  @override
  State<CurriculumView> createState() => _CurriculumViewState();
}

class _CurriculumViewState extends State<CurriculumView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _unitNameController = TextEditingController();

  Future<void> _showDeleteUnitConfirmationDialog(
    String unitId,
    String unitName,
  ) async {
    // ... (هذه الدالة تبقى كما هي)
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد أنك تريد حذف وحدة "$unitName"؟'),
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
                    .doc(unitId)
                    .delete();
                if (mounted) Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showAddUnitDialog() {
    // ... (هذه الدالة تبقى كما هي ما عدا جزء الإضافة)
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة وحدة جديدة'),
          content: TextField(
            controller: _unitNameController,
            autofocus: true,
            decoration: const InputDecoration(hintText: "اسم الوحدة/الفصل"),
          ),
          actions: [
            TextButton(
              child: const Text('إلغاء'),
              onPressed: () {
                _unitNameController.clear();
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: const Text('إضافة'),
              onPressed: () {
                if (_unitNameController.text.isNotEmpty) {
                  // **التعديل هنا**: إضافة الطابع الزمني
                  _firestore
                      .collection('Classes')
                      .doc(widget.classId)
                      .collection('Units')
                      .add({
                        'name': _unitNameController.text.trim(),
                        'createdAt':
                            FieldValue.serverTimestamp(), // إضافة وقت الإنشاء
                      });
                  _unitNameController.clear();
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
      body: StreamBuilder<QuerySnapshot>(
        // **التعديل هنا**: الترتيب حسب وقت الإنشاء
        stream: _firestore
            .collection('Classes')
            .doc(widget.classId)
            .collection('Units')
            .orderBy('createdAt', descending: false) // false تعني القديم أولاً
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('لا توجد وحدات. أضف وحدة جديدة!'));
          }
          final units = snapshot.data!.docs;
          return ListView.builder(
            itemCount: units.length,
            itemBuilder: (context, index) {
              final unitDoc = units[index];
              final unitName = unitDoc['name'];
              final unitId = unitDoc.id;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(
                    unitName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _showDeleteUnitConfirmationDialog(unitId, unitName);
                        },
                      ),
                      const Icon(Icons.arrow_forward_ios),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LessonListScreen(
                          classId: widget.classId,
                          unitId: unitId,
                          unitName: unitName,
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
        onPressed: _showAddUnitDialog,
        tooltip: 'إضافة وحدة',
        child: const Icon(Icons.add),
      ),
    );
  }
}
