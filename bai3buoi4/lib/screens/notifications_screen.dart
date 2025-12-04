import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final dataService = context.read<DataService>();
    final userId = auth.currentUser!.uid;
    final role = auth.userRole;

    if (role == 'librarian') {
      // Teacher: show sent notifications and provide a send button
      return Scaffold(
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: dataService.notificationsSentStream(userId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text("Chưa gửi thông báo nào"));
            }
            final docs = snapshot.data!.docs;
            // Sort by createdAt descending
            docs.sort((a, b) {
              final aTime = (a.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime(1970);
              final bTime = (b.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime(1970);
              return bTime.compareTo(aTime);
            });
            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, i) {
                final data = docs[i].data();
                final sent = data['sent'] as bool?;
                final sentColor = sent == true ? Colors.green : (sent == false ? Colors.red : Colors.grey);
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: ListTile(
                    leading: Icon(Icons.notifications, color: Colors.indigo),
                    title: Text(data['title'] ?? 'Thông báo'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(data['message'] ?? ''),
                        const SizedBox(height: 4),
                        Text(
                          'Trạng thái: ${sent == true ? 'Đã gửi ✓' : sent == false ? 'Gửi thất bại ✗' : 'Đang xử lý...'}',
                          style: TextStyle(fontSize: 12, color: sentColor),
                        ),
                      ],
                    ),
                    trailing: Text(data['createdAt']?.toDate().toString().split('.')[0] ?? ''),
                  ),
                );
              },
            );
          },
        ),
      );
    }

    // Default for student/parent: show received notifications
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: dataService.notificationsStream(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("Không có thông báo"));
        }
        final docs = snapshot.data!.docs;
        // Sort by createdAt descending
        docs.sort((a, b) {
          final aTime = (a.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime(1970);
          final bTime = (b.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime(1970);
          return bTime.compareTo(aTime);
        });
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data();
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.notifications, color: Colors.indigo),
                title: Text(data['title'] ?? 'Thông báo'),
                subtitle: Text(data['message'] ?? ''),
                trailing: Text(data['createdAt']?.toDate().toString().split('.')[0] ?? ''),
              ),
            );
          },
        );
      },
    );
  }
}