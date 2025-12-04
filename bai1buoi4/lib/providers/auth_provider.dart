import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// AuthProvider sử dụng Firebase Authentication để xử lý đăng ký và đăng nhập.
class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  bool _isLoggedIn = false;
  String? _email;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoggedIn => _isLoggedIn;
  String? get email => _email;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Đăng nhập bằng email và mật khẩu
  Future<void> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final UserCredential userCredential =
          await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      if (userCredential.user != null) {
        _email = email;
        _isLoggedIn = true;
      }
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getFirebaseErrorMessage(e);
    } catch (e) {
      _errorMessage = 'Lỗi đăng nhập: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Đăng ký tài khoản mới
  Future<void> register(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final UserCredential userCredential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      if (userCredential.user != null) {
        _email = email;
        _isLoggedIn = true;
      }
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getFirebaseErrorMessage(e);
    } catch (e) {
      _errorMessage = 'Lỗi đăng ký: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Đăng xuất
  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
      _isLoggedIn = false;
      _email = null;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Lỗi đăng xuất: $e';
      notifyListeners();
    }
  }

  /// Chuyển đổi Firebase error codes thành thông báo tiếng Việt
  String _getFirebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Mật khẩu quá yếu. Vui lòng sử dụng mật khẩu mạnh hơn.';
      case 'email-already-in-use':
        return 'Email này đã được sử dụng. Vui lòng sử dụng email khác.';
      case 'invalid-email':
        return 'Email không hợp lệ. Vui lòng kiểm tra lại.';
      case 'user-disabled':
        return 'Tài khoản này đã bị vô hiệu hóa.';
      case 'user-not-found':
        return 'Không tìm thấy tài khoản với email này.';
      case 'wrong-password':
        return 'Mật khẩu không chính xác.';
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không chính xác.';
      case 'operation-not-allowed':
        return 'Thao tác này không được phép.';
      default:
        return 'Lỗi xác thực: ${e.message}';
    }
  }
}
