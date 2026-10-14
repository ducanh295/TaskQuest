import 'package:flutter/material.dart';
import '../../core/theme/system_colors.dart';
import 'Dashboard_screens.dart';
import 'Quest_calendar_screens.dart';
import 'Shop_screens.dart';
import 'Profile_screens.dart';
import 'Create_task_screens.dart';

// man hinh chinh sau khi dang nhap, chua 4 tab + nut (+) tao quest

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final PageController _pageController = PageController();

  // GlobalKey: goi ham loadData() cua widget con tu ben ngoai (cross-tab refresh)
  final GlobalKey<DashboardContentState> _dashboardKey = GlobalKey();
  final GlobalKey<QuestListContentState> _questListKey = GlobalKey();
  int _currentTab = 0;

  void _goToTab(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: SystemColors.black,

      // an nut (+) o tab Profile
      floatingActionButton: _currentTab != 3
          ? FloatingActionButton(
              onPressed: () async {
                await Navigator.push(context, _slideRoute(const CreateTaskScreens()));
                // tao quest xong => refresh ca 2 tab
                _dashboardKey.currentState?.loadData();
                _questListKey.currentState?.loadData();
              },
              backgroundColor: SystemColors.neonCyan,
              child: const Icon(Icons.add, color: SystemColors.black),
            )
          : null,

      // Bottom Navigation Bar — luôn hiển thị
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: SystemColors.neonCyan.withValues(alpha: 0.3), width: 1)),
        ),
        child: BottomNavigationBar(
          backgroundColor: SystemColors.black.withValues(alpha: 0.92),
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: SystemColors.neonCyan,
          unselectedItemColor: SystemColors.textSecondary,
          currentIndex: _currentTab,
          onTap: _goToTab,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.electric_bolt), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.format_list_bulleted), label: 'Quest'),
            BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Shop'),
            BottomNavigationBarItem(icon: Icon(Icons.shield), label: 'Profile'),
          ],
        ),
      ),

      // NeverScrollableScrollPhysics: tat vuot ngang de tranh nham voi vuot quest card
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) => setState(() => _currentTab = index),
        children: [
          DashboardContent(
            key: _dashboardKey,
            onGoToProfile: () => _goToTab(3),
            // quest thay doi o Dashboard => bao tab Quest cap nhat lai
            onQuestChanged: () {
              setState(() {});
              _questListKey.currentState?.loadData();
            },
          ),
          QuestListContent(key: _questListKey),
          const ShopContent(),
          const ProfileContent(),
        ],
      ),
    );
  }

  // hieu ung slide tu phai sang trai khi mo man hinh moi
  Route _slideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 350),
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
          child: child,
        );
      },
    );
  }
}
