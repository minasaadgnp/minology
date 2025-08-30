import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class StudentHomeScreen extends StatelessWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Quizzes'),
        // 2. أضف هذا الجزء لإظهار الزر
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // 3. عند الضغط، يتم استدعاء دالة تسجيل الخروج
              AuthService().signOut();
            },
          )
        ],
      ),
      body: const Center(
        child: Text(
          'Welcome, Student!',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}