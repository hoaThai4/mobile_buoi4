import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _classCtrl = TextEditingController();
  final _studentCodeCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final dataService = context.read<DataService>();
      await dataService.addStudent({
        'name': _nameCtrl.text.trim(),
        'class': _classCtrl.text.trim(),
        'studentCode': _studentCodeCtrl.text.trim(),
        'createdAt': DateTime.now(),
      });
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm học sinh')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth > 600 ? 520.0 : double.infinity;
          return Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: cs.primaryContainer,
                              child: Icon(Icons.school,
                                  color: cs.onPrimaryContainer, size: 28),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                'Thông tin học sinh',
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Tên học sinh',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nhập tên học sinh'
                              : null,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _classCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Lớp',
                            prefixIcon: Icon(Icons.class_),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nhập lớp'
                              : null,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _studentCodeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Mã học sinh',
                            prefixIcon: Icon(Icons.qr_code_2),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nhập mã học sinh'
                              : null,
                          textInputAction: TextInputAction.done,
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: _loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Icon(Icons.check_circle_outline),
                            label: Text(
                                _loading ? 'Đang lưu...' : 'Thêm học sinh'),
                            onPressed: _loading ? null : _submit,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
