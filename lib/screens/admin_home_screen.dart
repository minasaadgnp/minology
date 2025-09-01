import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'class_list_view.dart';
import 'question_bank_screen.dart';
import 'quiz_management_screen.dart'; // استيراد الشاشة الجديدة

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final AuthService _authService = AuthService();
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    ClassListView(),
    QuestionBankScreen(),
    QuizManagementScreen(), // إضافة الشاشة الجديدة هنا
  ];

  // قائمة العناوين لتتغير مع كل قسم
  static const List<String> _titles = <String>[
    'الصفوف الدراسية',
    'بنك الأسئلة',
    'إدارة الاختبارات',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]), // العنوان يتغير ديناميكيًا
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _authService.signOut(),
          )
        ],
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.school),
            label: 'الصفوف',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: 'بنك الأسئلة',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment), // أيقونة جديدة للاختبارات
            label: 'الاختبارات',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: _onItemTapped,
      ),
    );
  }
}