import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../admin_dashboard.dart';
import '../admin_profile.dart';
import '../admin_property_approvals.dart';
import '../admin_system_reports.dart';
import '../admin_user_management.dart';
import '../../core/constants/app_colors.dart';

class AdminBottomNav extends StatelessWidget {
  final int currentIndex;
  final Color activeColor;

  const AdminBottomNav({
    super.key,
    required this.currentIndex,
    this.activeColor = AppColors.primary,
  });

  void _onTap(int index) {
    if (index == currentIndex) return;

    switch (index) {
      case 0:
        Get.offAll(() => const AdminDashboard());
        break;
      case 1:
        Get.off(() => const PropertyApprovals());
        break;
      case 2:
        Get.off(() => const AdminUserManagement());
        break;
      case 3:
        Get.off(() => const AdminSystemReports());
        break;
      case 4:
        Get.off(() => const AdminProfile());
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: _onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: activeColor,
      unselectedItemColor: Colors.grey,
      selectedFontSize: 11,
      unselectedFontSize: 10,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          activeIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.apartment_outlined),
          activeIcon: Icon(Icons.apartment),
          label: 'Properties',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people_outline),
          activeIcon: Icon(Icons.people),
          label: 'Users',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart_outlined),
          activeIcon: Icon(Icons.bar_chart),
          label: 'Reports',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}
