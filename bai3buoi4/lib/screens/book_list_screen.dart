import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';
import 'book_detail_screen.dart';
import 'manage_books_screen.dart';
import '../providers/book_provider.dart';

class BookListScreen extends StatefulWidget {
  const BookListScreen({super.key});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      context.read<BookProvider>().setSearch(_searchCtrl.text);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dataService = context.read<DataService>();
    final auth = context.watch<AuthService>();
    final isLibrarian = auth.userRole == 'librarian';
    final booksState = context.watch<BookProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách sách'),
        actions: [
          if (isLibrarian)
            IconButton(
              tooltip: 'Seed sách nổi tiếng',
              icon: const Icon(Icons.auto_awesome),
              onPressed: () async {
                try {
                  await dataService.seedFamousBooks();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Đã thêm bộ sách nổi tiếng mẫu')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Lỗi seed: $e')),
                    );
                  }
                }
              },
            ),
          if (isLibrarian)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                // Navigate to add book screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ManageBooksScreen()),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                labelText: 'Tìm kiếm sách (tiêu đề/tác giả)',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Tất cả'),
                  selected: booksState.availability == AvailabilityFilter.all,
                  onSelected: (_) =>
                      booksState.setAvailability(AvailabilityFilter.all),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Còn'),
                  selected:
                      booksState.availability == AvailabilityFilter.available,
                  onSelected: (_) =>
                      booksState.setAvailability(AvailabilityFilter.available),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Hết'),
                  selected:
                      booksState.availability == AvailabilityFilter.unavailable,
                  onSelected: (_) => booksState
                      .setAvailability(AvailabilityFilter.unavailable),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: dataService.booksStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Lỗi: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final searchLower = booksState.search.toLowerCase();
                final books = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final title = (data['title'] ?? '').toLowerCase();
                  final author = (data['author'] ?? '').toLowerCase();
                  final available = (data['available'] ?? true) as bool;
                  final matchesSearch = searchLower.isEmpty ||
                      title.contains(searchLower) ||
                      author.contains(searchLower);
                  final matchesAvail = booksState.availability ==
                          AvailabilityFilter.all
                      ? true
                      : booksState.availability == AvailabilityFilter.available
                          ? available
                          : !available;
                  return matchesSearch && matchesAvail;
                }).toList();
                if (books.isEmpty) {
                  return const Center(child: Text('Không có sách nào.'));
                }
                return ListView.builder(
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    final data = book.data() as Map<String, dynamic>;
                    final cover = (data['coverUrl'] ?? '').toString();
                    final available = (data['available'] ?? true) as bool;
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookDetailScreen(bookId: book.id),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: cover.isNotEmpty
                                    ? Image.network(cover,
                                        width: 60,
                                        height: 84,
                                        fit: BoxFit.cover)
                                    : Container(
                                        width: 60,
                                        height: 84,
                                        color: const Color(0xFFE9ECF5),
                                        child: const Icon(Icons.menu_book),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      (data['title'] ?? 'Không có tiêu đề')
                                          .toString(),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                        (data['author'] ?? 'Không rõ')
                                            .toString(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Chip(
                                          label:
                                              Text(available ? 'Còn' : 'Hết'),
                                          backgroundColor: available
                                              ? Colors.green.withOpacity(.15)
                                              : Colors.red.withOpacity(.15),
                                          labelStyle: TextStyle(
                                              color: available
                                                  ? Colors.green.shade800
                                                  : Colors.red.shade800),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton.tonal(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          BookDetailScreen(bookId: book.id),
                                    ),
                                  );
                                },
                                child: const Text('Xem'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
