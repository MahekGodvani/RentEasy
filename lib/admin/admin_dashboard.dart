import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import '../core/constants/app_colors.dart';
import 'admin_coupons.dart';
import 'admin_profile.dart';
import 'admin_property_approvals.dart';
import 'admin_support_tickets.dart';
import 'admin_system_reports.dart';
import 'admin_user_management.dart';
import 'widgets/admin_bottom_nav.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  static final List<Map<String, dynamic>> _actions = [
    {'icon': Icons.verified_outlined, 'title': 'Approvals'},
    {'icon': Icons.people_outline, 'title': 'Manage Users'},
    {'icon': Icons.report_problem_outlined, 'title': 'Complaints'},
    {'icon': Icons.local_offer_outlined, 'title': 'Coupons'},
    {'icon': Icons.key_outlined, 'title': 'Rentals'},
    {'icon': Icons.calendar_today_outlined, 'title': 'Visits'},
    {'icon': Icons.bar_chart_outlined, 'title': 'Reports'},
    {'icon': Icons.person_outline, 'title': 'Profile'},
  ];

  void _handleQuickAction(String title) {
    switch (title) {
      case 'Approvals':
        Get.to(() => const PropertyApprovals());
        break;
      case 'Manage Users':
        Get.to(() => const AdminUserManagement());
        break;
      case 'Complaints':
        Get.to(() => const AdminSupportTickets());
        break;
      case 'Coupons':
        Get.to(() => const AdminCoupons());
        break;
      case 'Rentals':
      case 'Visits':
      case 'Reports':
        Get.to(() => const AdminSystemReports());
        break;
      case 'Profile':
        Get.to(() => const AdminProfile());
        break;
      default:
        Get.snackbar(
          title,
          '$title module will be connected in an upcoming phase.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());

    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.apartment,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RentEasy',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Get.snackbar(
                'Notifications',
                '${controller.pendingPropertiesCount.value} pending properties • ${controller.openTicketsCount.value} open tickets',
                snackPosition: SnackPosition.BOTTOM,
                margin: const EdgeInsets.all(12),
              );
            },
            icon: const Icon(
              Icons.notifications_none,
              color: AppColors.navy,
            ),
          ),
          IconButton(
            onPressed: () => Get.to(() => const AdminProfile()),
            icon: const Icon(
              Icons.account_circle_outlined,
              color: AppColors.primary,
              size: 27,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome back, Admin! 👋',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Live platform overview from Firebase.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Platform Overview',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.38,
                  children: [
                    _statCard(
                      Icons.people_outline,
                      'Total Users',
                      '${controller.totalUsersCount.value}',
                      Colors.blue,
                      '${controller.totalTenantsCount.value}T / ${controller.totalOwnersCount.value}O',
                    ),
                    _statCard(
                      Icons.apartment,
                      'Properties',
                      '${controller.totalPropertiesCount.value}',
                      Colors.purple,
                      '${controller.approvedPropertiesCount.value} live',
                    ),
                    _statCard(
                      Icons.key_outlined,
                      'Active Rentals',
                      '${controller.activeRentalsCount.value}',
                      Colors.green,
                      'Approved',
                    ),
                    _statCard(
                      Icons.pending_actions,
                      'Approvals',
                      '${controller.pendingPropertiesCount.value}',
                      Colors.orange,
                      'Review',
                    ),
                    _statCard(
                      Icons.calendar_today_outlined,
                      'Visits',
                      '${controller.totalVisitsCount.value}',
                      Colors.teal,
                      '${controller.pendingVisitsCount.value} pending',
                    ),
                    _statCard(
                      Icons.warning_amber_outlined,
                      'Support Tickets',
                      '${controller.openTicketsCount.value}',
                      Colors.red,
                      'Open',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              _sectionTitle('Quick Actions'),
              const SizedBox(height: 12),
              GridView.builder(
                itemCount: _actions.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (context, index) {
                  final action = _actions[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _handleQuickAction(action['title'] as String),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              action['icon'] as IconData,
                              color: AppColors.primary,
                              size: 21,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            action['title'] as String,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 26),
              _sectionTitle('Pending Property Requests'),
              const SizedBox(height: 12),
              Obx(() {
                final requests = controller.pendingProperties;
                if (controller.isLoading.value && requests.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                if (requests.isEmpty) {
                  return _emptyMessage('No pending property requests');
                }
                return Column(
                  children: requests.map((request) {
                    final id = request['id'] as String;
                    final title = request['title'] as String;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(13),
                      decoration: _whiteCard(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.home_work_outlined,
                                  color: AppColors.primary,
                                  size: 23,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${request['ownerName']} • ${request['propertyType']}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      controller.rejectProperty(id, title),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                  ),
                                  child: const Text('Reject'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () =>
                                      controller.approveProperty(id, title),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Approve'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              }),
              const SizedBox(height: 26),
              _sectionTitle('Recent Activity'),
              const SizedBox(height: 12),
              Obx(() {
                final activities = controller.recentActivities;
                if (activities.isEmpty) {
                  return _emptyMessage('No recent activity yet');
                }
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: _whiteCard(),
                  child: Column(
                    children: activities.map((activity) {
                      final color = activity['color'] as Color;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: color.withValues(alpha: 0.12),
                              child: Icon(
                                activity['icon'] as IconData,
                                color: color,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activity['title'] as String,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    activity['subtitle'] as String,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    activity['time'] as String,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                );
              }),
              const SizedBox(height: 26),
              _sectionTitle('Recent Support Tickets'),
              const SizedBox(height: 12),
              Obx(() {
                final tickets = controller.recentTickets;
                if (tickets.isEmpty) {
                  return _emptyMessage('No support tickets');
                }
                return Column(
                  children: tickets.map((ticket) {
                    final status = ticket['status'] as String;
                    final Color badgeColor = status == 'resolved'
                        ? Colors.green
                        : status == 'pending'
                            ? Colors.orange
                            : Colors.red;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: _whiteCard(),
                      child: Row(
                        children: [
                          Icon(
                            Icons.report_problem_outlined,
                            color: badgeColor,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ticket['subject'] as String,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.navy,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  ticket['fullName'] as String,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                color: badgeColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              }),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'RentEasy Admin • Version 1.0',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AdminBottomNav(
        currentIndex: 0,
        activeColor: AppColors.primary,
      ),
    );
  }

  Widget _statCard(
    IconData icon,
    String label,
    String value,
    Color color,
    String note,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 23),
              Flexible(
                child: Text(
                  note,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: AppColors.navy,
      ),
    );
  }

  Widget _emptyMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _whiteCard(),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.grey),
      ),
    );
  }

  BoxDecoration _whiteCard() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.borderLight),
    );
  }
}
