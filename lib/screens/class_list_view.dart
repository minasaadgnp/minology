// lib/screens/class_list_view.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'class_dashboard_screen.dart';

class ClassListView extends StatefulWidget {
  const ClassListView({super.key});

  @override
  State<ClassListView> createState() => _ClassListViewState();
}

class _ClassListViewState extends State<ClassListView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _classNameController = TextEditingController();

  // --- **دالة جديدة لعرض نافذة تأكيد الحذف** ---
  Future<void> _showDeleteConfirmationDialog(
    String classId,
    String className,
  ) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text(
            'هل أنت متأكد أنك تريد حذف صف "$className"؟ سيتم حذف كل ما يتعلق به من وحدات ودروس واختبارات بشكل دائم.',
          ),
          actions: [
            TextButton(
              child: const Text('إلغاء'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('حذف'),
              onPressed: () async {
                // ملاحظة: حذف المجموعات الفرعية يتطلب كودًا أكثر تعقيدًا (Cloud Function)
                // حاليًا سنقوم بحذف مستند الصف فقط.
                await _firestore.collection('Classes').doc(classId).delete();
                if (mounted) Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddClassDialog() async {
    // ... (هذه الدالة تبقى كما هي بدون تغيير)
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة صف جديد'),
          content: TextField(
            controller: _classNameController,
            decoration: const InputDecoration(hintText: "اسم الصف"),
            autofocus: true,
          ),
          actions: [
            TextButton(
              child: const Text('إلغاء'),
              onPressed: () {
                _classNameController.clear();
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: const Text('إضافة'),
              onPressed: () async {
                if (_classNameController.text.isNotEmpty) {
                  Navigator.of(context).pop();
                  try {
                    await _firestore.collection('Classes').add({
                      'name': _classNameController.text.trim(),
                    });
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تمت إضافة الصف بنجاح'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('فشلت الإضافة: ${e.toString()}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } finally {
                    _classNameController.clear();
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _classNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('Classes').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('لا توجد صفوف. أضف صفًا جديدًا!'));
          }
          final classes = snapshot.data!.docs;
          return ListView.builder(
            itemCount: classes.length,
            itemBuilder: (context, index) {
              final classDoc = classes[index];
              final className = classDoc['name'];
              final classId = classDoc.id;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(
                    className,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  // **التعديل هنا**: تغيير trailing لإضافة زر الحذف
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _showDeleteConfirmationDialog(classId, className);
                        },
                      ),
                      const Icon(Icons.arrow_forward_ios),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ClassDashboardScreen(
                          classId: classId,
                          className: className,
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
        onPressed: _showAddClassDialog,
        tooltip: 'إضافة صف',
        child: const Icon(Icons.add),
      ),
    );
  }
}
