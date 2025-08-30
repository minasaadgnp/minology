
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<bool> isAdmin() async {
    final user = _auth.currentUser;
    // An admin must be logged in and not anonymous
    if (user == null || user.isAnonymous) return false;
    final doc = await _firestore.collection('Admins').doc(user.uid).get();
    return doc.exists;
  }

  // A single, simple sign-in function for everyone
  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      print("Sign In Error: ${e.toString()}");
      return null;
    }
  }
  
  // We will build the student creation logic from the admin panel later
  // Future<void> createStudentAccount(...)

  Future<void> signOut() async {
    await _auth.signOut();
  }
}