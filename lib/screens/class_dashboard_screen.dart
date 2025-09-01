// lib/screens/class_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'student_list_screen.dart';
import 'curriculum_view.dart'; // سننشئ هذا الملف تاليًا

class ClassDashboardScreen extends StatelessWidget {
  final String classId;
  final String className;

  const ClassDashboardScreen({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // عدد التبويبات
      child: Scaffold(
        appBar: AppBar(
          title: Text(className),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.book_outlined), text: 'المنهج'),
              Tab(icon: Icon(Icons.group_outlined), text: 'الطلاب'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // الواجهة الأولى: عرض المنهج (الوحدات والدروس)
            CurriculumView(classId: classId),
            
            // الواجهة الثانية: عرض قائمة الطلاب
            StudentListScreen(classId: classId, className: className),
          ],
        ),
      ),
    );
  }
}