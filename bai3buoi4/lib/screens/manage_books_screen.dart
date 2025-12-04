import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import '../services/data_service.dart';
import '../services/cloudinary_service.dart';

class ManageBooksScreen extends StatefulWidget {
  const ManageBooksScreen({super.key});

  @override
  State<ManageBooksScreen> createState() => _ManageBooksScreenState();
}

class _ManageBooksScreenState extends State<ManageBooksScreen> {
  final _titleCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  File? _imageFile;
  bool _uploading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  Future<void> _addBook() async {
    if (_titleCtrl.text.trim().isEmpty || _authorCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tiêu đề và tác giả')),
      );
      return;
    }
    setState(() => _uploading = true);
    try {
      String? coverUrl;
      if (_imageFile != null) {
        coverUrl = await CloudinaryService.uploadImage(_imageFile!);
      }
      final dataService = context.read<DataService>();
      await dataService.addBook({
        'title': _titleCtrl.text.trim(),
        'author': _authorCtrl.text.trim(),
        'description': _descriptionCtrl.text.trim(),
        'coverUrl': coverUrl,
        'available': true,
      });
      _titleCtrl.clear();
      _authorCtrl.clear();
      _descriptionCtrl.clear();
      setState(() => _imageFile = null);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Thêm sách thành công!')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataService = context.read<DataService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý sách')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _AddBookCard(
              titleCtrl: _titleCtrl,
              authorCtrl: _authorCtrl,
              descriptionCtrl: _descriptionCtrl,
              imageFile: _imageFile,
              uploading: _uploading,
              onPickImage: _pickImage,
              onAdd: _uploading ? null : _addBook,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: dataService.booksStream(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Lỗi: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(child: Text('Chưa có sách nào.'));
                  }
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data();
                      final title = (data['title'] ?? '').toString();
                      final author = (data['author'] ?? '').toString();
                      final desc = (data['description'] ?? '').toString();
                      final cover = (data['coverUrl'] ?? '').toString();
                      final available = (data['available'] ?? true) as bool;
                      return Card(
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: cover.isNotEmpty
                                ? Image.network(
                                    cover,
                                    width: 50,
                                    height: 70,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 50,
                                    height: 70,
                                    color: const Color(0xFFE9ECF5),
                                    child: const Icon(Icons.menu_book),
                                  ),
                          ),
                          title: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tác giả: $author',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                desc,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Chip(
                                    label: Text(available ? 'Còn' : 'Hết'),
                                    backgroundColor: available
                                        ? Colors.green.withOpacity(.15)
                                        : Colors.red.withOpacity(.15),
                                    labelStyle: TextStyle(
                                      color: available
                                          ? Colors.green.shade800
                                          : Colors.red.shade800,
                                    ),
                                  ),
                                  const Spacer(),
                                  Switch(
                                    value: available,
                                    onChanged: (v) async {
                                      try {
                                        await dataService.updateBook(doc.id, {
                                          'available': v,
                                        });
                                      } catch (e) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text('Lỗi: $e')),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'edit') {
                                _showEditSheet(context, doc.id, data);
                              } else if (value == 'delete') {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text('Xóa sách'),
                                    content: const Text(
                                      'Bạn có chắc chắn muốn xóa sách này?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text('Hủy'),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text('Xóa'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  try {
                                    await dataService.deleteBook(doc.id);
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Đã xóa sách'),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text('Lỗi: $e')),
                                      );
                                    }
                                  }
                                }
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Sửa')),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Xóa'),
                              ),
                            ],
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
      ),
    );
  }
}

class _AddBookCard extends StatelessWidget {
  final TextEditingController titleCtrl;
  final TextEditingController authorCtrl;
  final TextEditingController descriptionCtrl;
  final File? imageFile;
  final bool uploading;
  final VoidCallback? onAdd;
  final VoidCallback onPickImage;

  const _AddBookCard({
    required this.titleCtrl,
    required this.authorCtrl,
    required this.descriptionCtrl,
    required this.imageFile,
    required this.uploading,
    required this.onAdd,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.library_add),
                const SizedBox(width: 8),
                Text(
                  'Thêm sách mới',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                if (uploading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Tiêu đề sách'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: authorCtrl,
              decoration: const InputDecoration(labelText: 'Tác giả'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionCtrl,
              decoration: const InputDecoration(labelText: 'Mô tả'),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: onPickImage,
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Chọn ảnh bìa'),
                ),
                const SizedBox(width: 12),
                if (imageFile != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      imageFile!,
                      width: 50,
                      height: 70,
                      fit: BoxFit.cover,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Thêm sách'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on _ManageBooksScreenState {
  void _showEditSheet(
    BuildContext context,
    String id,
    Map<String, dynamic> data,
  ) {
    final titleCtrl = TextEditingController(
      text: (data['title'] ?? '').toString(),
    );
    final authorCtrl = TextEditingController(
      text: (data['author'] ?? '').toString(),
    );
    final descCtrl = TextEditingController(
      text: (data['description'] ?? '').toString(),
    );
    File? newImage;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            Future<void> pick() async {
              final picker = ImagePicker();
              final pickedFile =
                  await picker.pickImage(source: ImageSource.gallery);
              if (pickedFile != null) {
                setSheetState(() {
                  newImage = File(pickedFile.path);
                });
              }
            }

            Future<void> save() async {
              if (saving) return;
              setSheetState(() => saving = true);
              try {
                String? coverUrl = (data['coverUrl'] as String?)?.toString();
                if (newImage != null) {
                  coverUrl = await CloudinaryService.uploadImage(newImage!);
                }
                await context.read<DataService>().updateBook(id, {
                  'title': titleCtrl.text.trim(),
                  'author': authorCtrl.text.trim(),
                  'description': descCtrl.text.trim(),
                  'coverUrl': coverUrl,
                });
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã cập nhật sách')),
                  );
                }
              } catch (e) {
                setSheetState(() => saving = false);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.edit_note),
                      const SizedBox(width: 8),
                      Text(
                        'Sửa sách',
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      if (saving)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Tiêu đề'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: authorCtrl,
                    decoration: const InputDecoration(labelText: 'Tác giả'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: 'Mô tả'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          await pick();
                          setSheetState(() {});
                        },
                        icon: const Icon(Icons.image_outlined),
                        label: const Text('Đổi ảnh bìa'),
                      ),
                      const SizedBox(width: 12),
                      if (newImage != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            newImage!,
                            width: 50,
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: saving ? null : save,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Lưu thay đổi'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
