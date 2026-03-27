import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String?> login({
    required String userEmail,
    required String userPassword,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: userEmail,
        password: userPassword,
      );

      final doc = await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .get();

      if (!doc.exists) {
        await _auth.signOut();
        return 'No account found in the database.';
      }

      final role = doc.get('role') as String?;
      if (role == null) {
        await _auth.signOut();
        return 'Account has no role assigned.';
      }

      // Save role locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userRole', role);
      currentUserRole = role;
      return null;

    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return 'No user found with this email.';
      if (e.code == 'wrong-password') return 'Incorrect password.';
      if (e.code == 'invalid-credential') return 'Invalid email or password.';
      if (e.code == 'invalid-email') return 'The email address is badly formatted.';
      return e.message ?? 'An auth error occurred.';
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  void signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userRole'); // clear on sign out
    currentUserRole = null;
    await _auth.signOut();
  }

  Future<String?> getUserRole() async {
    try{
      final user = _auth.currentUser;
      print('getUserRole: currentUser = ${user?.uid}');
      if (user == null) return null;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      print('getUserRole: doc exists = ${doc.exists}');
      print('getUserRole: doc data = ${doc.data()}');
      if (!doc.exists) return null;

      final role = doc.get('role') as String?;
      print('getUserRole: role = $role');
      return role;
    } catch(e){
      print('getUserRole ERROR: $e');
      return null;
    }


  }
}