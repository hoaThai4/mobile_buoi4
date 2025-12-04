import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AuthService extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  User? get currentUser => _auth.currentUser;
  String? _userRole;

  String? get userRole => _userRole;

  AuthService() {
    // Listen to auth state changes so we always keep userRole in sync
    _auth.userChanges().listen((user) async {
      if (user != null) {
        _userRole = await getUserRole();
        // update FCM token for this user
        _updateFcmTokenForCurrentUser();
      } else {
        _userRole = null;
      }
      notifyListeners();
    });
  }

  Future<User?> register(String email, String password, String role, {String? studentCode, String? linkedStudentCode}) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = cred.user;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
        'name': user.email?.split('@').first ?? 'User',
        'avatar': null,
        'role': role,
        'studentCode': role == 'student' ? studentCode : null,
        'linkedStudentCode': role == 'parent' ? linkedStudentCode : null,
      });
      _userRole = role;
      // Save FCM token if available
      await _updateFcmTokenForCurrentUser();
    }
    notifyListeners();
    return user;
  }

  Future signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    // Ensure user document exists
    final uid = _auth.currentUser!.uid;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (!doc.exists) {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'email': _auth.currentUser!.email,
        'createdAt': FieldValue.serverTimestamp(),
        'name': _auth.currentUser!.email?.split('@').first ?? 'User',
        'avatar': null,
        'role': 'student', // default role
      });
    }
    // Fetch role after sign in
    _userRole = await getUserRole();
    // update FCM token for this user
    await _updateFcmTokenForCurrentUser();
    notifyListeners();
  }

  Future<void> _updateFcmTokenForCurrentUser() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'fcmToken': token,
          'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      // ignore token update errors silently
    }
  }

  Future signOut() async {
    await _auth.signOut();
    _userRole = null;
    notifyListeners();
  }

  Future<String?> getUserRole() async {
    if (currentUser == null) return null;
    final doc = await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).get();
    if (doc.exists) {
      return doc.data()?['role'] as String?;
    } else {
      // If document doesn't exist, create it with default role
      await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).set({
        'email': currentUser!.email,
        'createdAt': FieldValue.serverTimestamp(),
        'name': currentUser!.email?.split('@').first ?? 'User',
        'avatar': null,
        'role': 'student',
      });
      return 'student';
    }
  }
}
