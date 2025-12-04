import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'book_list_screen.dart';
import 'loan_history_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'manage_books_screen.dart';
import 'manage_loans_screen.dart';
// import 'statistics_screen.dart';
import 'admin_dashboard_screen.dart';
import 'manage_users_screen.dart';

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
    final role = auth.userRole ?? 'user';

    // Define role-specific tabs
    final userTabs = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Sách'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.history), label: 'Lịch sử mượn'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.notifications), label: 'Thông báo'),
    ];

    final librarianTabs = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(
          icon: Icon(Icons.dashboard), label: 'Bảng điều khiển'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.manage_accounts), label: 'Quản lý sách'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.assignment), label: 'Quản lý mượn'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.people), label: 'Người dùng'),
    ];

    final userScreens = <Widget>[
      const BookListScreen(),
      const LoanHistoryScreen(),
      const NotificationsScreen(),
    ];

    final librarianScreens = <Widget>[
      const AdminDashboardScreen(),
      const ManageBooksScreen(),
      const ManageLoansScreen(),
      const ManageUsersScreen(),
    ];

    final tabs = role == 'librarian' ? librarianTabs : userTabs;
    final screens = role == 'librarian' ? librarianScreens : userScreens;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Thư viện'),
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
