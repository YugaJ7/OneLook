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

  Future<void> updateName(String name) => _change((user) async {
        await user.updateDisplayName(name);
        await confirmWrite(_firestore.collection('users').doc(user.uid).set({
          'profile': {'name': name}
        }, SetOptions(merge: true)));
        Get.find<UserController>().setName(name);
      });

  /// Sends a link to [email]. The address changes once the link is opened.
  Future<void> changeEmail({required String email, required String password}) =>
      _change((user) async {
        await _confirmIdentity(user, password);
        await user.verifyBeforeUpdateEmail(email);
      });

  Future<void> changePassword(
          {required String current, required String next}) =>
      _change((user) async {
        await _confirmIdentity(user, current);
        await user.updatePassword(next);
      });

  Future<void> _change(Future<void> Function(User user) action) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Please log in again.');
    try {
      await action(user);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthError(e);
    }
  }

  // A phone left unlocked must not be enough to take over the account.
  Future<void> _confirmIdentity(User user, String password) =>
      user.reauthenticateWithCredential(EmailAuthProvider.credential(
          email: user.email ?? '', password: password));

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
        return Exception('This password is too weak.');
      case 'requires-recent-login':
        return Exception('Please log out, log in again and retry.');
      case 'operation-not-allowed':
        return Exception('This operation is not allowed.');
      default:
        return Exception('Auth Error: ${e.message}');
    }
  }
}
