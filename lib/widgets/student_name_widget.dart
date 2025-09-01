// lib/widgets/student_name_widget.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentNameWidget extends StatelessWidget {
  final String studentId;

  const StudentNameWidget({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('Students')
          .doc(studentId)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Text('جاري التحميل...');
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Text(
            'طالب غير معروف',
            style: TextStyle(color: Colors.red),
          );
        }

        final studentData = snapshot.data!.data() as Map<String, dynamic>;
        final studentName = studentData['name'] ?? 'بلا اسم';

        return Text(
          studentName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        );
      },
    );
  }
}
