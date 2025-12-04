import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';

class SendNotificationScreen extends StatefulWidget {
  const SendNotificationScreen({super.key});

  @override
  State<SendNotificationScreen> createState() => _SendNotificationScreenState();
}

class _SendNotificationScreenState extends State<SendNotificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  String? _selectedUserId;
  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chọn người nhận')));
      return;
    }
    setState(() => _loading = true);
    try {
      final dataService = context.read<DataService>();
      final senderId = context.read<AuthService>().currentUser?.uid;
      await dataService.addNotification({
        'title': _titleCtrl.text.trim(),
        'message': _messageCtrl.text.trim(),
        'targetUserId': _selectedUserId,
        'senderId': senderId,
        'createdAt': DateTime.now(),
      });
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
      appBar: AppBar(title: const Text('Gửi thông báo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Tiêu đề'),
                validator: (v) => (v == null || v.isEmpty) ? 'Nhập tiêu đề' : null,
              ),
              TextFormField(
                controller: _messageCtrl,
                decoration: const InputDecoration(labelText: 'Nội dung'),
                maxLines: 3,
                validator: (v) => (v == null || v.isEmpty) ? 'Nhập nội dung' : null,
              ),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: dataService.usersStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Text('Không có người dùng');
                  }
                  final users = snapshot.data!.docs;
                  return DropdownButtonFormField<String>(
                    value: _selectedUserId,
                    items: users.map((doc) {
                      final data = doc.data();
                      return DropdownMenuItem<String>(
                        value: doc.id,
                        child: Text('${data['name'] ?? 'User'} (${data['role'] ?? 'unknown'})'),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedUserId = v),
                    decoration: const InputDecoration(labelText: 'Chọn người nhận'),
                    validator: (v) => v == null ? 'Chọn người nhận' : null,
                  );
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading ? const CircularProgressIndicator() : const Text('Gửi thông báo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}