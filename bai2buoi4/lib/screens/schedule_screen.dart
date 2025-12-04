import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final _subjectCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _roomCtrl = TextEditingController();
  List<String> _selectedStudentCodes = [];
  bool _saving = false;

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _roomCtrl.dispose();
    super.dispose();
  }

  Future<void> _createSchedule(String userId, DataService dataService) async {
    if (_subjectCtrl.text.isEmpty ||
        _dateCtrl.text.isEmpty ||
        _timeCtrl.text.isEmpty ||
        _roomCtrl.text.isEmpty ||
        _selectedStudentCodes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Vui lòng điền đầy đủ thông tin và chọn ít nhất 1 học sinh')));
      return;
    }
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('schedules').add({
        'subject': _subjectCtrl.text.trim(),
        'date': _dateCtrl.text.trim(),
        'time': _timeCtrl.text.trim(),
        'room': _roomCtrl.text.trim(),
        'studentCodes': _selectedStudentCodes,
        'createdBy': userId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _subjectCtrl.clear();
      _dateCtrl.clear();
      _timeCtrl.clear();
      _roomCtrl.clear();
      _selectedStudentCodes.clear();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tạo lịch thành công')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _showCreateScheduleDialog(String userId, DataService dataService) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tạo lịch học'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _subjectCtrl,
                  decoration: const InputDecoration(labelText: 'Môn học'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _dateCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Ngày (dd/mm/yyyy)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _timeCtrl,
                  decoration: const InputDecoration(labelText: 'Giờ (HH:mm)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _roomCtrl,
                  decoration: const InputDecoration(labelText: 'Phòng học'),
                ),
                const SizedBox(height: 12),
                const Text('Chọn học sinh:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: dataService.usersStream(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }
                    final students = snapshot.data!.docs.where((doc) {
                      final role = doc.data()['role'];
                      final code = doc.data()['studentCode'];
                      return role == 'student' &&
                          code != null &&
                          code.toString().isNotEmpty;
                    }).toList();

                    return Column(
                      children: students.map((doc) {
                        final code = doc.data()['studentCode'] ?? '';
                        final name = doc.data()['name'] ?? 'Không có tên';
                        final codeStr = code.toString();
                        final isSelected =
                            _selectedStudentCodes.contains(codeStr);

                        return CheckboxListTile(
                          value: isSelected,
                          onChanged: (value) {
                            setDialogState(() {
                              if (value == true) {
                                _selectedStudentCodes.add(codeStr);
                              } else {
                                _selectedStudentCodes.remove(codeStr);
                              }
                            });
                          },
                          title: Text('$codeStr - $name'),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed:
                  _saving ? null : () => _createSchedule(userId, dataService),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Tạo'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final dataService = context.read<DataService>();
    final userId = auth.currentUser!.uid;
    final role = auth.userRole;

    if (role == 'teacher') {
      // Teachers: view all schedules
      return _buildTeacherScheduleView(userId, dataService);
    } else {
      // Students/Parents: view their schedules
      return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: dataService.userStream(userId),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
            return const Center(child: Text('Không tìm thấy thông tin user'));
          }
          final userData = userSnapshot.data!.data()!;
          final userRole = userData['role'];
          String? studentCode;

          if (userRole == 'student') {
            studentCode = userData['studentCode'];
          } else if (userRole == 'parent') {
            studentCode = userData['linkedStudentCode'];
          }

          if (studentCode == null || studentCode.trim().isEmpty) {
            return const Center(
                child: Text('Vui lòng cập nhật mã học sinh để xem lịch'));
          }

          return _buildStudentScheduleView(studentCode, dataService);
        },
      );
    }
  }

  Widget _buildTeacherScheduleView(String userId, DataService dataService) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: dataService.schedulesStream(''),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Không có lịch học"),
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: ElevatedButton(
                    onPressed: () => _showCreateScheduleDialog(
                        userId, context.read<DataService>()),
                    child: const Text('Tạo lịch'),
                  ),
                ),
              ],
            ),
          );
        }
        final docs = snapshot.data!.docs;
        docs.sort((a, b) {
          final aDate = (a.data()['date'] as String?) ?? '';
          final bDate = (b.data()['date'] as String?) ?? '';
          return aDate.compareTo(bDate);
        });
        return Stack(
          children: [
            ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, i) {
                final doc = docs[i];
                final data = doc.data();
                final docId = doc.id;
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: ListTile(
                    leading:
                        const Icon(Icons.calendar_today, color: Colors.indigo),
                    title: Text(data['subject'] ?? 'Môn học'),
                    subtitle: Text('${data['date']} - ${data['time']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(data['room'] ?? ''),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, size: 20),
                          onSelected: (value) async {
                            if (value == 'delete') {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Xác nhận xóa'),
                                  content: const Text(
                                      'Bạn có chắc muốn xóa lịch học này?'),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Hủy')),
                                    ElevatedButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Xóa')),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                try {
                                  await dataService.deleteSchedule(docId);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text('Đã xóa lịch')));
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Lỗi: $e')));
                                  }
                                }
                              }
                            }
                          },
                          itemBuilder: (ctx) => [
                            const PopupMenuItem(
                                value: 'delete',
                                child: Row(children: [
                                  Icon(Icons.delete,
                                      size: 18, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Xóa',
                                      style: TextStyle(color: Colors.red))
                                ])),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Positioned(
              bottom: 16,
              right: 16,
              child: FloatingActionButton(
                onPressed: () => _showCreateScheduleDialog(
                    userId, context.read<DataService>()),
                tooltip: 'Tạo lịch',
                child: const Icon(Icons.add),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStudentScheduleView(
      String studentCode, DataService dataService) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: dataService.schedulesStream(studentCode),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("Không có lịch học"));
        }
        final docs = snapshot.data!.docs;
        docs.sort((a, b) {
          final aDate = (a.data()['date'] as String?) ?? '';
          final bDate = (b.data()['date'] as String?) ?? '';
          return aDate.compareTo(bDate);
        });
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data();
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.calendar_today, color: Colors.indigo),
                title: Text(data['subject'] ?? 'Môn học'),
                subtitle: Text('${data['date']} - ${data['time']}'),
                trailing: Text(data['room'] ?? ''),
              ),
            );
          },
        );
      },
    );
  }
}
