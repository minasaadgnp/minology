// lib/screens/curriculum_view.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'lesson_list_screen.dart'; // استيراد شاشة الدروس الجديدة

class CurriculumView extends StatefulWidget {
  final String classId;
  const CurriculumView({super.key, required this.classId});

  @override
  State<CurriculumView> createState() => _CurriculumViewState();
}

class _CurriculumViewState extends State<CurriculumView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _unitNameController = TextEditingController();

  void _showAddUnitDialog() {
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
                  _firestore
                      .collection('Classes')
                      .doc(widget.classId)
                      .collection('Units')
                      .add({'name': _unitNameController.text.trim()});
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
        stream: _firestore
            .collection('Classes')
            .doc(widget.classId)
            .collection('Units')
            .orderBy('name')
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
                  title: Text(unitName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // **التعديل هنا**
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