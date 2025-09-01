// lib/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<bool> isAdmin() async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) return false;
    final doc = await _firestore.collection('Admins').doc(user.uid).get();
    return doc.exists;
  }

  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      print("Sign In Error: ${e.toString()}");
      return null;
    }
  }
  
  // --- تم تعديل هذه الدالة ---
  Future<String?> createStudentAccount({
    required String email,
    required String password,
    required String name,
    required String classId,
  }) async {
    try {
      FirebaseApp tempApp = await Firebase.initializeApp(
        name: 'tempApp-${DateTime.now().millisecondsSinceEpoch}',
        options: Firebase.app().options,
      );

      UserCredential userCredential = await FirebaseAuth.instanceFor(app: tempApp)
          .createUserWithEmailAndPassword(email: email, password: password);
      
      User? newUser = userCredential.user;

      if (newUser != null) {
        // **التغيير هنا**: الحفظ في المجموعة الرئيسية الجديدة
        await _firestore
            .collection('Students')
            .doc(newUser.uid) 
            .set({
              'name': name,
              'email': email,
              'uid': newUser.uid,
              'classId': classId, // حفظ معرف الصف هنا
            });

        await tempApp.delete();
        return null; 
      }
      await tempApp.delete();
      return "Failed to create user object.";
    } on FirebaseAuthException catch (e) {
      return e.message; 
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}