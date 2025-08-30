import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentListScreen extends StatefulWidget {
  final String classId;
  final String className;

  const StudentListScreen({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.className), // عرض اسم الصف في العنوان
      ),
      body: StreamBuilder<QuerySnapshot>(
        // الاستماع للتغيرات في مجموعة الطلاب الفرعية الخاصة بهذا الصف
        stream: _firestore
            .collection('Classes')
            .doc(widget.classId)
            .collection('Students')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('لا يوجد طلاب في هذا الصف بعد.'));
          }
          if (snapshot.hasError) {
            return const Center(child: Text('حدث خطأ ما.'));
          }

          final students = snapshot.data!.docs;

          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final studentDoc = students[index];
              // قد لا يكون الإيميل موجوداً في البداية، لذلك نضع نصًا بديلاً
              final studentName = studentDoc['name'] ?? 'لا يوجد اسم';
              final studentEmail = studentDoc['email'] ?? 'لا يوجد بريد إلكتروني';

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(studentName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(studentEmail),
                  onTap: () {
                    // TODO: يمكن إضافة وظيفة لعرض تفاصيل الطالب أو نتائجه
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: سنقوم ببرمجة هذه الوظيفة في الخطوة التالية
          print('Add student button pressed');
        },
        tooltip: 'إضافة طالب',
        child: const Icon(Icons.person_add),
      ),
    );
  }
}