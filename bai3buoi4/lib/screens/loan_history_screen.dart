import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';

class LoanHistoryScreen extends StatelessWidget {
  const LoanHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataService = context.read<DataService>();
    final auth = context.watch<AuthService>();
    final userId = auth.currentUser!.uid;
    final isLibrarian = auth.userRole == 'librarian';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử mượn sách'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: dataService.loansStream(isLibrarian ? '' : userId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final loans = snapshot.data!.docs;
          if (loans.isEmpty) {
            return const Center(child: Text('Không có lịch sử mượn sách.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: loans.length,
            itemBuilder: (context, index) {
              final loan = loans[index];
              final data = loan.data() as Map<String, dynamic>;
              final borrowDate = (data['borrowDate'] as Timestamp?)?.toDate();
              final dueDate = (data['dueDate'] as Timestamp?)?.toDate();
              final returnDate = (data['returnDate'] as Timestamp?)?.toDate();
              final loanDays = (data['loanDays'] ?? 14) as int;
              final isReturned = returnDate != null;

              int? daysRemaining;
              bool isOverdue = false;
              if (!isReturned && dueDate != null) {
                daysRemaining = dueDate.difference(DateTime.now()).inDays;
                isOverdue = daysRemaining < 0;
              }

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('books')
                    .doc(data['bookId'])
                    .get(),
                builder: (context, bookSnapshot) {
                  if (!bookSnapshot.hasData) {
                    return const Card(
                        child: ListTile(title: Text('Đang tải...')));
                  }
                  final bookData =
                      bookSnapshot.data!.data() as Map<String, dynamic>;
                  final title = (bookData['title'] ?? 'Không rõ').toString();
                  final cover = (bookData['coverUrl'] ?? '').toString();

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: cover.isNotEmpty
                                ? Image.network(cover,
                                    width: 50, height: 70, fit: BoxFit.cover)
                                : Container(
                                    width: 50,
                                    height: 70,
                                    color: const Color(0xFFE9ECF5),
                                    child: const Icon(Icons.menu_book),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                    maxLines: 2),
                                const SizedBox(height: 6),
                                Text(
                                    'Mượn: ${borrowDate?.toLocal().toString().split(' ')[0] ?? 'N/A'}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                                if (dueDate != null)
                                  Text(
                                      'Hạn trả: ${dueDate.toLocal().toString().split(' ')[0]}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                if (returnDate != null)
                                  Text(
                                      'Đã trả: ${returnDate.toLocal().toString().split(' ')[0]}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    Chip(
                                      label: Text(
                                          isReturned ? 'Đã trả' : 'Đang mượn'),
                                      backgroundColor: isReturned
                                          ? Colors.grey.withOpacity(.15)
                                          : Colors.blue.withOpacity(.15),
                                      labelStyle: TextStyle(
                                        color: isReturned
                                            ? Colors.grey.shade800
                                            : Colors.blue.shade800,
                                      ),
                                    ),
                                    if (!isReturned && daysRemaining != null)
                                      Chip(
                                        label: Text(
                                          isOverdue
                                              ? 'Quá hạn ${-daysRemaining} ngày'
                                              : 'Còn $daysRemaining ngày',
                                        ),
                                        backgroundColor: isOverdue
                                            ? Colors.red.withOpacity(.15)
                                            : daysRemaining <= 1
                                                ? Colors.orange.withOpacity(.15)
                                                : Colors.green.withOpacity(.15),
                                        labelStyle: TextStyle(
                                          color: isOverdue
                                              ? Colors.red.shade800
                                              : daysRemaining <= 1
                                                  ? Colors.orange.shade800
                                                  : Colors.green.shade800,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (!isReturned)
                            Column(
                              children: [
                                if (!isLibrarian)
                                  FilledButton.tonal(
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          title: const Text('Trả sách'),
                                          content: const Text(
                                              'Bạn muốn trả sách này?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, false),
                                              child: const Text('Hủy'),
                                            ),
                                            FilledButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: const Text('Trả'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        await dataService.updateLoan(loan.id, {
                                          'returnDate':
                                              FieldValue.serverTimestamp(),
                                        });
                                        await dataService.updateBook(
                                            data['bookId'],
                                            {'available': true});
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                                content: Text(
                                                    'Đã trả sách thành công!')),
                                          );
                                        }
                                      }
                                    },
                                    child: const Text('Trả sách'),
                                  ),
                                if (isLibrarian)
                                  ElevatedButton(
                                    onPressed: () async {
                                      await dataService.updateLoan(loan.id, {
                                        'returnDate':
                                            FieldValue.serverTimestamp(),
                                      });
                                      await dataService.updateBook(
                                          data['bookId'], {'available': true});
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Đã xác nhận trả sách!')),
                                        );
                                      }
                                    },
                                    child: const Text('Trả'),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
