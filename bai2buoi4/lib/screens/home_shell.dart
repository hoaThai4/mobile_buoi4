import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'schedule_screen.dart';
import 'grades_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final role = auth.userRole ?? 'student';

    // Define role-specific tabs
    final studentTabs = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today), label: 'Lịch học'),
      const BottomNavigationBarItem(icon: Icon(Icons.grade), label: 'Điểm số'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.notifications), label: 'Thông báo'),
    ];

    final teacherTabs = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
      const BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Lịch'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.grade), label: 'Quản lý điểm'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.notifications), label: 'Thông báo'),
    ];

    final studentScreens = <Widget>[
      const HomeContent(),
      const ScheduleScreen(),
      const GradesScreen(),
      const NotificationsScreen(),
    ];

    final teacherScreens = <Widget>[
      const HomeContent(),
      const ScheduleScreen(),
      const GradesScreen(),
      const NotificationsScreen(),
    ];

    final tabs = role == 'teacher' ? teacherTabs : studentTabs;
    final screens = role == 'teacher' ? teacherScreens : studentScreens;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Trường học'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthService>().signOut(),
          ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: tabs,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.indigo,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
      // teacher floating button handled in Notifications or HomeScreen if needed
    );
  }
}
