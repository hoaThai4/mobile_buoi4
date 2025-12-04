import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';
import '../widgets/app_card.dart';
import '../widgets/status_chip.dart';
import 'manage_books_screen.dart';
import 'manage_loans_screen.dart';
import 'statistics_screen.dart';
import 'manage_users_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.read<DataService>();
    final books$ = data.booksStream();
    final users$ = data.usersStream();
    final activeLoans$ = FirebaseFirestore.instance
        .collection('loans')
        .where('returnDate', isNull: true)
        .snapshots();
    final loans$ = FirebaseFirestore.instance.collection('loans').snapshots();

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Bảng điều khiển',
                      style: Theme.of(context).textTheme.headlineSmall),
                ),
                IconButton(
                  tooltip: 'Làm mới',
                  onPressed: () {},
                  icon: const Icon(Icons.refresh),
                )
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 110,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _StatTile(
                      label: 'Sách', icon: Icons.menu_book, stream: books$),
                  _StatTile(
                      label: 'Người dùng',
                      icon: Icons.people_alt,
                      stream: users$),
                  _StatTile(
                      label: 'Đang mượn',
                      icon: Icons.assignment_turned_in,
                      stream: activeLoans$),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.insights_outlined),
                      const SizedBox(width: 8),
                      Text('Top sách được mượn nhiều',
                          style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: loans$,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final counts = <String, int>{};
                      for (final d in snapshot.data!.docs) {
                        final bookId = (d.data()['bookId'] ?? '').toString();
                        if (bookId.isEmpty) continue;
                        counts[bookId] = (counts[bookId] ?? 0) + 1;
                      }
                      final entries = counts.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value));
                      final top = entries.take(5).toList();
                      if (top.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('Chưa có dữ liệu mượn sách.'),
                        );
                      }
                      return Column(
                        children: [
                          for (final e in top)
                            FutureBuilder<DocumentSnapshot>(
                              future: FirebaseFirestore.instance
                                  .collection('books')
                                  .doc(e.key)
                                  .get(),
                              builder: (context,
                                  AsyncSnapshot<DocumentSnapshot> bookSnap) {
                                if (!bookSnap.hasData) {
                                  return const ListTile(
                                    leading: Icon(Icons.book_outlined),
                                    title: Text('Đang tải...'),
                                  );
                                }
                                final doc = bookSnap.data!;
                                final data =
                                    doc.data() as Map<String, dynamic>?;
                                final title =
                                    (data?['title'] ?? 'Không rõ').toString();
                                return ListTile(
                                  leading: const Icon(Icons.book_outlined),
                                  title: Text(title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  trailing: StatusChip(
                                      label: 'x${e.value}',
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary),
                                );
                              },
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Tác vụ nhanh',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _QuickAction(
                  icon: Icons.manage_accounts,
                  label: 'Quản lý sách',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ManageBooksScreen())),
                ),
                _QuickAction(
                  icon: Icons.assignment,
                  label: 'Quản lý mượn',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ManageLoansScreen())),
                ),
                _QuickAction(
                  icon: Icons.people,
                  label: 'Quản lý người dùng',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ManageUsersScreen())),
                ),
                _QuickAction(
                  icon: Icons.bar_chart,
                  label: 'Thống kê',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const StatisticsScreen())),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Stream<QuerySnapshot> stream;
  const _StatTile(
      {required this.label, required this.icon, required this.stream});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: AppCard(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(right: 12),
        child: StreamBuilder<QuerySnapshot>(
          stream: stream,
          builder: (context, snapshot) {
            final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(radius: 22, child: Icon(icon)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$count',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Removed unused _CountCard to keep file clean.

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side:
            BorderSide(color: Theme.of(context).dividerColor.withOpacity(.25)),
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
    );
  }
}
