import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';

class AddGradeScreen extends StatefulWidget {
  const AddGradeScreen({super.key});

  @override
  State<AddGradeScreen> createState() => _AddGradeScreenState();
}

class _AddGradeScreenState extends State<AddGradeScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedStudentId;
  final _subjectCtrl = TextEditingController();
  final _scoreCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _loading = false;
  Map<String, String> _studentCodes = {}; // docId -> studentCode

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedStudentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chọn học sinh')));
      return;
    }
    setState(() => _loading = true);
    try {
      final dataService = context.read<DataService>();
      final studentCode = _studentCodes[_selectedStudentId] ?? _selectedStudentId!;
      await dataService.addGrade({
        'studentCode': studentCode,
        'subject': _subjectCtrl.text.trim(),
        'score': double.parse(_scoreCtrl.text.trim()),
        'note': _noteCtrl.text.trim(),
        'createdAt': DateTime.now(),
      });

      final auth = context.read<AuthService>();
      final senderId = auth.currentUser?.uid;

      // Send notification to student
      final usersSnapshot = await dataService.usersStream().first;
      final studentUsers = usersSnapshot.docs.where(
        (doc) => doc.data()['studentCode'] == studentCode,
      );
      if (studentUsers.isNotEmpty) {
        final studentUser = studentUsers.first;
        await dataService.addNotification({
          'title': 'Điểm mới',
          'message': 'Bạn có điểm môn ${_subjectCtrl.text.trim()}: ${double.parse(_scoreCtrl.text.trim())}',
          'targetUserId': studentUser.id,
          'senderId': senderId,
          'createdAt': DateTime.now(),
        });
      }

      // Send notification to parent
      final parentUsers = usersSnapshot.docs.where(
        (doc) => doc.data()['linkedStudentCode'] == studentCode,
      );
      if (parentUsers.isNotEmpty) {
        final parentUser = parentUsers.first;
        await dataService.addNotification({
          'title': 'Điểm mới của con',
          'message': 'Con bạn có điểm môn ${_subjectCtrl.text.trim()}: ${double.parse(_scoreCtrl.text.trim())}',
          'targetUserId': parentUser.id,
          'senderId': senderId,
          'createdAt': DateTime.now(),
        });
      }

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataService = context.read<DataService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm điểm')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: dataService.studentsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Text('Không có học sinh');
                  }
                  final students = snapshot.data!.docs;
                  _studentCodes.clear();
                  final items = students.map((doc) {
                    final data = doc.data();
                    // prefer studentCode, but treat empty/'null' strings as missing
                    final rawCode = data['studentCode'] as String?;
                    String code;
                    if (rawCode != null) {
                      final trimmed = rawCode.trim();
                      if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
                        code = doc.id;
                      } else {
                        code = trimmed;
                      }
                    } else {
                      code = doc.id;
                    }
                    _studentCodes[doc.id] = code;
                    final name = (data['name'] as String?) ?? 'Học sinh';
                    return DropdownMenuItem<String>(
                      value: doc.id, // use doc.id as unique value
                      child: Text('$name ($code)'),
                    );
                  }).toList();
                  return DropdownButtonFormField<String>(
                    value: _selectedStudentId,
                    items: items,
                    onChanged: (v) => setState(() => _selectedStudentId = v),
                    decoration: const InputDecoration(labelText: 'Chọn học sinh'),
                    validator: (v) => v == null ? 'Chọn học sinh' : null,
                  );
                },
              ),
              if (_selectedStudentId != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextFormField(
                    initialValue: _studentCodes[_selectedStudentId] ?? _selectedStudentId,
                    decoration: const InputDecoration(labelText: 'Mã học sinh (đã chọn)'),
                    readOnly: true,
                  ),
                ),

              // If teacher needs to enter a code manually (e.g. student not in list)
              const SizedBox(height: 8),
              TextButton(
                onPressed: () async {
                  final manual = await showDialog<String?>(
                    context: context,
                    builder: (context) {
                      final ctrl = TextEditingController();
                      return AlertDialog(
                        title: const Text('Nhập mã học sinh thủ công'),
                        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Mã học sinh')),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                          TextButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('OK')),
                        ],
                      );
                    },
                  );
                  if (manual != null && manual.isNotEmpty) {
                    setState(() {
                      _selectedStudentId = manual;
                    });
                  }
                },
                child: const Text('Hoặc nhập mã học sinh thủ công'),
              ),
              TextFormField(
                controller: _subjectCtrl,
                decoration: const InputDecoration(labelText: 'Môn học'),
                validator: (v) => (v == null || v.isEmpty) ? 'Nhập môn học' : null,
              ),
              TextFormField(
                controller: _scoreCtrl,
                decoration: const InputDecoration(labelText: 'Điểm'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Nhập điểm';
                  final score = double.tryParse(v);
                  if (score == null || score < 0 || score > 10) return 'Điểm phải từ 0-10';
                  return null;
                },
              ),
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(labelText: 'Ghi chú'),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading ? const CircularProgressIndicator() : const Text('Thêm điểm'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}