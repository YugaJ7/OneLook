import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/utils/firestore_write.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool get isLoggedIn => _auth.currentUser != null;
  User? get currentUser => _auth.currentUser;
  String? get currentUserId => _auth.currentUser?.uid;

  // SIGN UP with Email & Password + Save Name
  Future<User?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        await user.updateDisplayName(name);
        await confirmWrite(_firestore.collection('users').doc(user.uid).set({
          'profile': {
            'name': name,
            'email': email,
            'age': null,
            'gender': null,
          }
        }));
        Get.find<UserController>().setUserData(user);
        return user;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      throw Exception('Signup failed: ${e.toString()}');
    }
  }

  // LOGIN with Email & Password
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      Get.find<UserController>().setUserData(userCredential.user);
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // Email a link for choosing a new password
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Don't reveal which addresses have an account.
      if (e.code == 'user-not-found') return;
      throw _handleFirebaseAuthError(e);
    }
  }

  // CHECK if user is already logged in
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
    Get.find<UserController>().setUserData(null);
  }

  // PRIVATE ERROR HANDLER
  Exception _handleFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return Exception('Invalid email format.');
      case 'user-disabled':
        return Exception('User has been disabled.');
      case 'user-not-found':
        return Exception('No user found with this email.');
      case 'wrong-password':
        return Exception('Incorrect password.');
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return Exception('Incorrect email or password.');
      case 'network-request-failed':
        return Exception('No internet connection. Please try again.');
      case 'too-many-requests':
        return Exception('Too many attempts. Please try again later.');
      case 'email-already-in-use':
        return Exception('Email already registered.');
      case 'weak-password':
        return Exception('Password should be at least 6 characters.');
      case 'operation-not-allowed':
        return Exception('This operation is not allowed.');
      default:
        return Exception('Auth Error: ${e.message}');
    }
  }
}
