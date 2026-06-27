import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/report_viewmodel.dart';
import 'home_screen.dart';
import '../education/education_screen.dart';
import '../profile/profile_screen.dart';
import '../report/report_screen.dart';
import '../transaction/add_transaction_screen.dart';

class MainAppScreen extends StatefulWidget {
  const MainAppScreen({super.key});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  int currentIndex = 0;
  bool _initialized = false;

  final _pages = const [
    HomeScreen(),
    ReportScreen(),
    EducationScreen(),
    ProfileScreen(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
      final user = authViewModel.currentUser;
      final homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
      final profileViewModel = Provider.of<ProfileViewModel>(
        context,
        listen: false,
      );
      final reportViewModel = Provider.of<ReportViewModel>(
        context,
        listen: false,
      );
      if (user != null) {
        homeViewModel.init(user.uid);
        profileViewModel.init(user.uid);
        reportViewModel.init(user.uid);
      } else {
        homeViewModel.initDummy();
        profileViewModel.initDummy();
        reportViewModel.initDummy();
      }
      _initialized = true;
    }
  }

  void _onBottomTap(int index) {
    setState(() => currentIndex = index);
  }

  void _openAddTransaction() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );
    // Refresh data setelah kembali dari tambah transaksi
    if (mounted) {
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
      final user = authViewModel.currentUser;
      if (user != null) {
        Provider.of<HomeViewModel>(context, listen: false).init(user.uid);
        Provider.of<ReportViewModel>(context, listen: false).init(user.uid);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: currentIndex, children: _pages),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddTransaction,
        backgroundColor: const Color(0xFF4CAF50),
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          color: Colors.white,
          elevation: 8,
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_rounded, 'Home'),
                _buildNavItem(1, Icons.bar_chart_rounded, 'Report'),
                const SizedBox(width: 48),
                _buildNavItem(2, Icons.menu_book_rounded, 'Education'),
                _buildNavItem(3, Icons.person_rounded, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final selected = currentIndex == index;
    return InkWell(
      onTap: () => _onBottomTap(index),
      child: SizedBox(
        width: 60,
        height: 60,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected
                  ? const Color(0xFF4CAF50)
                  : const Color(0xFF9E9E9E),
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: selected
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFF9E9E9E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
