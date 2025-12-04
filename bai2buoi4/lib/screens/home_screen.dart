import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import 'schedule_screen.dart';
import 'grades_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'add_grade_screen.dart';
import 'send_notification_screen.dart';
import 'add_student_screen.dart';
import 'create_schedule_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _screens = [
    HomeContent(),
    ScheduleScreen(),
    GradesScreen(),
    NotificationsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final isTeacher = auth.userRole == 'teacher';

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý Trường học"),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthService>().signOut(),
          )
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Lịch học',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grade),
            label: 'Điểm số',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Thông báo',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.indigo,
        onTap: _onItemTapped,
      ),
      floatingActionButton: isTeacher
          ? FloatingActionButton(
              onPressed: () {
                // Show menu to add grade or notification
                showModalBottomSheet(
                  context: context,
                  builder: (_) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person_add),
                        title: const Text('Thêm học sinh'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const AddStudentScreen()));
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.event_available),
                        title: const Text('Tạo lịch'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const CreateScheduleScreen()));
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.grade),
                        title: const Text('Thêm điểm'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const AddGradeScreen()));
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.notifications),
                        title: const Text('Gửi thông báo'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const SendNotificationScreen()));
                        },
                      ),
                    ],
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final role = auth.userRole;

    if (role == 'teacher') {
      return const TeacherDashboard();
    } else if (role == 'student') {
      return const StudentDashboard();
    } else if (role == 'parent') {
      return const ParentDashboard();
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.school, size: 100, color: Colors.indigo),
          SizedBox(height: 20),
          Text(
            'Chào mừng đến với\nỨng dụng Quản lý Trường học',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final dataService = context.read<DataService>();
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bảng điều khiển Giáo viên',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: cs.primary,
              ),
            ),
            const SizedBox(height: 24),
            StreamBuilder<QuerySnapshot>(
              stream: dataService.studentsStream(),
              builder: (context, studentsSnap) {
                final studentCount =
                    studentsSnap.hasData ? studentsSnap.data!.docs.length : 0;
                return StreamBuilder<QuerySnapshot>(
                  stream: dataService.gradesStream(''),
                  builder: (context, gradesSnap) {
                    final gradeCount =
                        gradesSnap.hasData ? gradesSnap.data!.docs.length : 0;
                    return StreamBuilder<QuerySnapshot>(
                      stream: dataService.schedulesStream(''),
                      builder: (context, schedulesSnap) {
                        final scheduleCount = schedulesSnap.hasData
                            ? schedulesSnap.data!.docs.length
                            : 0;
                        return Row(
                          children: [
                            Expanded(
                                child: _buildStatCard(
                                    context,
                                    'Học sinh',
                                    studentCount.toString(),
                                    Icons.people,
                                    Colors.blue)),
                            const SizedBox(width: 12),
                            Expanded(
                                child: _buildStatCard(
                                    context,
                                    'Điểm',
                                    gradeCount.toString(),
                                    Icons.grade,
                                    Colors.orange)),
                            const SizedBox(width: 12),
                            Expanded(
                                child: _buildStatCard(
                                    context,
                                    'Lịch học',
                                    scheduleCount.toString(),
                                    Icons.event,
                                    Colors.green)),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 28),
            Text(
              'Hành động nhanh',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                _buildActionCard(
                    context, 'Thêm học sinh', Icons.person_add, Colors.indigo,
                    () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddStudentScreen()));
                }),
                _buildActionCard(
                    context, 'Tạo lịch học', Icons.event_available, Colors.teal,
                    () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CreateScheduleScreen()));
                }),
                _buildActionCard(
                    context, 'Nhập điểm', Icons.grade, Colors.deepOrange, () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddGradeScreen()));
                }),
                _buildActionCard(context, 'Gửi thông báo',
                    Icons.notifications_active, Colors.purple, () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SendNotificationScreen()));
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value,
      IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w800, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon,
      Color color, VoidCallback onTap) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final dataService = context.read<DataService>();
    final cs = Theme.of(context).colorScheme;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: dataService.userStream(auth.currentUser!.uid),
      builder: (context, userSnap) {
        if (!userSnap.hasData)
          return const Center(child: CircularProgressIndicator());

        final userData = userSnap.data!.data();
        final studentName = userData?['name'] ?? 'Học sinh';
        final studentCode = userData?['studentCode'] ?? '';

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [cs.primary, cs.primary.withOpacity(0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        child:
                            Icon(Icons.school, size: 40, color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Xin chào!',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white.withOpacity(0.9)),
                            ),
                            Text(
                              studentName,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            if (studentCode.isNotEmpty)
                              Text(
                                'Mã HS: $studentCode',
                                style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withOpacity(0.85)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (studentCode.isNotEmpty) ...[
                  Text(
                    'Điểm gần đây',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface),
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<QuerySnapshot>(
                    stream: dataService.gradesStream(studentCode),
                    builder: (context, gradeSnap) {
                      if (!gradeSnap.hasData || gradeSnap.data!.docs.isEmpty) {
                        return const Card(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(child: Text('Chưa có điểm')),
                          ),
                        );
                      }
                      final grades = gradeSnap.data!.docs.take(3).toList();
                      return Column(
                        children: grades.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: cs.primaryContainer,
                                child: Text(
                                  '${data['score'] ?? 0}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: cs.onPrimaryContainer),
                                ),
                              ),
                              title: Text(data['subject'] ?? 'Môn học',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text(data['note'] ?? ''),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Lịch học sắp tới',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface),
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<QuerySnapshot>(
                    stream: dataService.schedulesStream(studentCode),
                    builder: (context, scheduleSnap) {
                      if (!scheduleSnap.hasData ||
                          scheduleSnap.data!.docs.isEmpty) {
                        return const Card(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(child: Text('Chưa có lịch học')),
                          ),
                        );
                      }
                      final schedules =
                          scheduleSnap.data!.docs.take(3).toList();
                      return Column(
                        children: schedules.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: Icon(Icons.event, color: cs.primary),
                              title: Text(data['subject'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle:
                                  Text('${data['date']} - ${data['time']}'),
                              trailing: Text(data['room'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ] else
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                          child: Text(
                              'Vui lòng cập nhật mã học sinh trong hồ sơ')),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ParentDashboard extends StatelessWidget {
  const ParentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final dataService = context.read<DataService>();
    final cs = Theme.of(context).colorScheme;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: dataService.userStream(auth.currentUser!.uid),
      builder: (context, userSnap) {
        if (!userSnap.hasData)
          return const Center(child: CircularProgressIndicator());

        final userData = userSnap.data!.data();
        final parentName = userData?['name'] ?? 'Phụ huynh';
        final linkedCode = userData?['linkedStudentCode'] ?? '';

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.teal, Colors.teal.shade300],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        child: Icon(Icons.family_restroom,
                            size: 40, color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Xin chào!',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white.withOpacity(0.9)),
                            ),
                            Text(
                              parentName,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            if (linkedCode.isNotEmpty)
                              Text(
                                'Mã HS con: $linkedCode',
                                style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withOpacity(0.85)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (linkedCode.isNotEmpty) ...[
                  Text(
                    'Kết quả học tập',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface),
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<QuerySnapshot>(
                    stream: dataService.gradesStream(linkedCode),
                    builder: (context, gradeSnap) {
                      if (!gradeSnap.hasData || gradeSnap.data!.docs.isEmpty) {
                        return const Card(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(child: Text('Con chưa có điểm')),
                          ),
                        );
                      }
                      final grades = gradeSnap.data!.docs;
                      final avg = grades.fold<double>(0, (sum, doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            return sum + (data['score'] ?? 0).toDouble();
                          }) /
                          grades.length;

                      return Card(
                        color: cs.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    '${grades.length}',
                                    style: TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w800,
                                        color: cs.onPrimaryContainer),
                                  ),
                                  Text('Môn học',
                                      style: TextStyle(
                                          color: cs.onPrimaryContainer)),
                                ],
                              ),
                              Container(
                                  width: 1,
                                  height: 50,
                                  color:
                                      cs.onPrimaryContainer.withOpacity(0.3)),
                              Column(
                                children: [
                                  Text(
                                    avg.toStringAsFixed(1),
                                    style: TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w800,
                                        color: cs.onPrimaryContainer),
                                  ),
                                  Text('Điểm TB',
                                      style: TextStyle(
                                          color: cs.onPrimaryContainer)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Lịch học gần đây',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface),
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<QuerySnapshot>(
                    stream: dataService.schedulesStream(linkedCode),
                    builder: (context, scheduleSnap) {
                      if (!scheduleSnap.hasData ||
                          scheduleSnap.data!.docs.isEmpty) {
                        return const Card(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(child: Text('Chưa có lịch học')),
                          ),
                        );
                      }
                      final schedules =
                          scheduleSnap.data!.docs.take(3).toList();
                      return Column(
                        children: schedules.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: Icon(Icons.calendar_today,
                                  color: Colors.teal),
                              title: Text(data['subject'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle:
                                  Text('${data['date']} - ${data['time']}'),
                              trailing: Text(data['room'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ] else
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                          child: Text(
                              'Vui lòng liên kết mã học sinh của con trong hồ sơ')),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
