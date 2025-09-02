// lib/screens/student_home_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'student_lesson_list_screen.dart'; 
import 'student_profile_screen.dart';
import 'active_quizzes_view.dart';

// هذه الواجهة ستعرض المنهج فقط
class CurriculumTabView extends StatelessWidget {
  final String classId;
  const CurriculumTabView({super.key, required this.classId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Classes')
          .doc(classId)
          .collection('Units')
          .orderBy('createdAt')
          .snapshots(),
      builder: (context, unitSnapshot) {
        if (unitSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!unitSnapshot.hasData || unitSnapshot.data!.docs.isEmpty) {
          return const Center(child: Text('لا يوجد منهج دراسي متاح لهذا الصف بعد.'));
        }
        
        final units = unitSnapshot.data!.docs;

        return ListView.builder(
          itemCount: units.length,
          itemBuilder: (context, index) {
            final unitDoc = units[index];
            final unitName = unitDoc['name'];
            final unitId = unitDoc.id;

            return Card(
              margin: const EdgeInsets.all(10),
              child: ListTile(
                title: Text(unitName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => StudentLessonListScreen(
                        classId: classId,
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
    );
  }
}

// الشاشة الرئيسية الجديدة التي تحتوي على التبويبات
class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  final AuthService _authService = AuthService();
  
  Future<DocumentSnapshot> _getStudentData() {
    final currentUser = FirebaseAuth.instance.currentUser;
    return FirebaseFirestore.instance.collection('Students').doc(currentUser!.uid).get();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: _getStudentData(),
      builder: (context, studentSnapshot) {
        if (studentSnapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
        }
        if (studentSnapshot.hasError || !studentSnapshot.hasData || !studentSnapshot.data!.exists) {
          return Scaffold(appBar: AppBar(), body: const Center(child: Text('لم نتمكن من العثور على بياناتك')));
        }
        
        final studentData = studentSnapshot.data!.data() as Map<String, dynamic>;
        final classId = studentData['classId'];

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('الرئيسية'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.person_outline),
                  tooltip: 'الملف الشخصي',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const StudentProfileScreen()),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () => _authService.signOut(),
                )
              ],
              // **التعديل هنا**: إزالة الأيقونات من التبويبات
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'المنهج'),
                  Tab(text: 'الاختبارات النشطة'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                CurriculumTabView(classId: classId),
                ActiveQuizzesView(classId: classId),
              ],
            ),
          ),
        );
      },
    );
  }
}