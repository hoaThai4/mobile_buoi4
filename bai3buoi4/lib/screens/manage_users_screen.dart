import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';
import '../widgets/app_card.dart';
import '../widgets/status_chip.dart';

class ManageUsersScreen extends StatelessWidget {
  const ManageUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.read<DataService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý người dùng')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: data.usersStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snapshot.data!.docs;
          if (users.isEmpty) {
            return const Center(child: Text('Chưa có người dùng.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final u = users[index];
              final d = u.data();
              final name = (d['name'] ?? '').toString();
              final email = (d['email'] ?? '').toString();
              final currentRole = (d['role'] ?? 'user').toString();
              final isLibrarian = currentRole == 'librarian';
              return AppCard(
                margin: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: isLibrarian
                          ? Colors.indigo.withOpacity(.2)
                          : Colors.blue.withOpacity(.2),
                      child: Text(
                        name.isNotEmpty
                            ? name[0].toUpperCase()
                            : email[0].toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isLibrarian ? Colors.indigo : Colors.blue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.isNotEmpty ? name : 'Người dùng',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(email,
                              style: Theme.of(context).textTheme.bodySmall),
                          const SizedBox(height: 6),
                          StatusChip(
                            label: isLibrarian ? 'Thủ thư' : 'Người dùng',
                            color: isLibrarian
                                ? Colors.indigo
                                : Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<String>(
                      initialValue: currentRole,
                      onSelected: (v) async {
                        try {
                          await data.updateUser(u.id, {'role': v});
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Đã cập nhật vai trò')),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Lỗi: $e')),
                            );
                          }
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'user', child: Text('Người dùng')),
                        PopupMenuItem(
                            value: 'librarian', child: Text('Thủ thư')),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
