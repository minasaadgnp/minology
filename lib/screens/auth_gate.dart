import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'admin_home_screen.dart';
import 'login_screen.dart';
import 'student_home_screen.dart';
import '../services/auth_service.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // If user is not logged in, show login screen
        if (!snapshot.hasData) {
          return const LoginScreen();
        }

        // If user is logged in, check if they are an admin
        return FutureBuilder<bool>(
          future: authService.isAdmin(),
          builder: (context, adminSnapshot) {
            // Show a loading indicator while checking
            if (adminSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // If user is an admin, show admin home
            if (adminSnapshot.data == true) {
              return const AdminHomeScreen();
            } else {
              // Otherwise, show student home
              return const StudentHomeScreen();
            }
          },
        );
      },
    );
  }
}
