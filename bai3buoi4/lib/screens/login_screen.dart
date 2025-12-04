import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final pass = TextEditingController();
  String role = 'user'; // default
  bool isLogin = true;
  bool loading = false;

  bool _isValidEmail(String value) {
    final v = value.trim();
    if (v.isEmpty) return false;
    final regex = RegExp(r'^[\w\.-]+@[\w\.-]+\.[A-Za-z]{2,}$');
    return regex.hasMatch(v);
  }

  Future<void> _submit() async {
    final e = email.text.trim();
    final p = pass.text.trim();

    if (!_isValidEmail(e)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Email không hợp lệ. Vui lòng nhập dạng ten@domain.com')),
      );
      return;
    }
    if (p.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mật khẩu phải từ 6 ký tự trở lên')),
      );
      return;
    }

    setState(() => loading = true);
    try {
      final auth = context.read<AuthService>();
      if (isLogin) {
        await auth.signIn(e, p);
      } else {
        await auth.register(e, p, role);
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(isLogin ? "Đăng nhập" : "Đăng ký",
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(labelText: "Email"),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: pass,
                  decoration: const InputDecoration(labelText: "Mật khẩu"),
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                ),
                if (!isLogin) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: role,
                    items: const [
                      DropdownMenuItem(
                          value: 'user', child: Text('Người dùng')),
                      DropdownMenuItem(
                          value: 'librarian', child: Text('Thủ thư')),
                    ],
                    onChanged: (v) => setState(() => role = v!),
                    decoration: const InputDecoration(labelText: 'Vai trò'),
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: loading ? null : _submit,
                  child: loading
                      ? const CircularProgressIndicator()
                      : Text(isLogin ? "Đăng nhập" : "Tạo tài khoản"),
                ),
                TextButton(
                  onPressed: () => setState(() => isLogin = !isLogin),
                  child: Text(isLogin
                      ? "Chưa có tài khoản? Đăng ký"
                      : "Đã có tài khoản? Đăng nhập"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
