// lib/screens/student_profile_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  final _currentUser = FirebaseAuth.instance.currentUser;

  Future<Map<String, String>> _fetchAllUnits() async {
    final unitsSnapshot = await FirebaseFirestore.instance.collectionGroup('Units').get();
    final Map<String, String> unitsMap = {};
    for (var doc in unitsSnapshot.docs) {
      unitsMap[doc.id] = doc['name'];
    }
    return unitsMap;
  }
  
  Future<List<DocumentSnapshot>> _fetchStudentResults() {
    return FirebaseFirestore.instance
        .collection('Results')
        .where('studentId', isEqualTo: _currentUser!.uid)
        .get()
        .then((snapshot) => snapshot.docs);
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return const Scaffold(body: Center(child: Text("الرجاء تسجيل الدخول")));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ملخص الأداء'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait([_fetchStudentResults(), _fetchAllUnits()]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('حدث خطأ في جلب البيانات'));
          }
          if (!snapshot.hasData || (snapshot.data![0] as List).isEmpty) {
            return const Center(child: Text('لا توجد نتائج لعرض الإحصائيات.'));
          }

          final results = snapshot.data![0] as List<DocumentSnapshot>;
          final unitsMap = snapshot.data![1] as Map<String, String>;
          
          // --- **حساب الإحصائيات العامة** ---
          int totalQuizzesTaken = results.length;
          int totalCorrectAnswers = 0;
          int totalQuestionsAnswered = 0;

          for (var result in results) {
            final data = result.data() as Map<String, dynamic>;
            totalCorrectAnswers += (data['score'] as num).toInt();
            totalQuestionsAnswered += (data['totalQuestions'] as num).toInt();
          }
          
          double overallAverage = totalQuestionsAnswered > 0 
              ? (totalCorrectAnswers / totalQuestionsAnswered) * 100 
              : 0.0;

          // --- حساب الإحصائيات حسب الوحدة ---
          final Map<String, List<int>> performanceByUnit = {};
          for (var result in results) {
            final data = result.data() as Map<String, dynamic>;
            final unitId = data['unitId'];
            final score = (data['score'] as num).toInt();
            final totalQuestions = (data['totalQuestions'] as num).toInt();

            if (unitId != null) {
              if (performanceByUnit.containsKey(unitId)) {
                performanceByUnit[unitId]![0] += score;
                performanceByUnit[unitId]![1] += totalQuestions;
              } else {
                performanceByUnit[unitId] = [score, totalQuestions];
              }
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // **البطاقة الجديدة لعرض الملخص العام**
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('ملخص الأداء العام', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatColumn('الاختبارات', '$totalQuizzesTaken'),
                          _buildStatColumn('إجمالي الأسئلة', '$totalQuestionsAnswered'),
                          _buildStatColumn('المعدل العام', '${overallAverage.toStringAsFixed(1)}%'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'أداؤك حسب الوحدة الدراسية',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ...performanceByUnit.entries.map((entry) {
                final unitId = entry.key;
                final unitName = unitsMap[unitId] ?? 'وحدة غير معروفة';
                final correctAnswers = entry.value[0];
                final totalAnswers = entry.value[1];
                final percentage = totalAnswers > 0 ? (correctAnswers / totalAnswers) * 100 : 0.0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          unitName,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: percentage / 100,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'معدل الإجابات الصحيحة: ${percentage.toStringAsFixed(1)}% ($correctAnswers / $totalAnswers)',
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  // **دالة مساعدة لبناء أعمدة الإحصائيات**
  Widget _buildStatColumn(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }
}