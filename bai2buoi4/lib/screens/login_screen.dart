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
  final studentCode = TextEditingController();
  String role = 'student'; // default
  bool isLogin = true;
  bool loading = false;

  Future<void> _submit() async {
    if (!mounted) return;
    setState(() => loading = true);
    try {
      final auth = context.read<AuthService>();
      if (isLogin) {
        await auth.signIn(email.text.trim(), pass.text.trim());
      } else {
        if (role == 'student' || role == 'parent') {
          if (studentCode.text.trim().isEmpty) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nhập mã học sinh')));
            }
            return;
          }
        }
        await auth.register(
          email.text.trim(),
          pass.text.trim(),
          role,
          studentCode: role == 'student' ? studentCode.text.trim() : null,
          linkedStudentCode: role == 'parent' ? studentCode.text.trim() : null,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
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
                    decoration: const InputDecoration(labelText: "Email")),
                const SizedBox(height: 8),
                TextField(
                    controller: pass,
                    decoration: const InputDecoration(labelText: "Mật khẩu"),
                    obscureText: true),
                if (!isLogin) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: role,
                    items: const [
                      DropdownMenuItem(
                          value: 'student', child: Text('Học sinh')),
                      DropdownMenuItem(
                          value: 'parent', child: Text('Phụ huynh')),
                      DropdownMenuItem(
                          value: 'teacher', child: Text('Giáo viên')),
                    ],
                    onChanged: (v) => setState(() => role = v!),
                    decoration: const InputDecoration(labelText: 'Vai trò'),
                  ),
                  if (role == 'student' || role == 'parent') ...[
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: studentCode,
                      decoration: InputDecoration(
                        labelText: role == 'student'
                            ? 'Mã học sinh'
                            : 'Mã học sinh của con',
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Nhập mã học sinh' : null,
                    ),
                  ],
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
