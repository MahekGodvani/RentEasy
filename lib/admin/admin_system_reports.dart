import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/reports_controller.dart';
import '../core/constants/app_colors.dart';
import 'admin_profile.dart';
import 'widgets/admin_bottom_nav.dart';

class AdminSystemReports extends StatelessWidget {
  const AdminSystemReports({super.key});

  static const List<String> _periods = ['Today', 'This Week', 'This Month'];
  static const List<String> _days = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReportsController());

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColors.reportsPrimary,
                      size: 27,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Get.to(() => const AdminProfile()),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0EEFF),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFD8D4FF),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: AppColors.reportsPrimary,
                        size: 29,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'System Reports',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF20202C),
                      ),
                    ),
                  ),
                  SizedBox(height: 5),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Live platform metrics, visits & rental requests',
                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF555568),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFEDEDF2)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  children: [
                    Obx(() {
                      final selectedPeriod = controller.selectedPeriod.value;
                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F0FC),
                          borderRadius: BorderRadius.circular(27),
                        ),
                        child: Row(
                          children: List.generate(_periods.length, (index) {
                            final selected = selectedPeriod == index;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: GestureDetector(
                                  onTap: () => controller.selectPeriod(index),
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.reportsPrimary
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(30),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.reportsPrimary
                                            : const Color(0xFFD0CEE0),
                                      ),
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        _periods[index],
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: selected
                                              ? Colors.white
                                              : const Color(0xFF4F4F62),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      );
                    }),
                    const SizedBox(height: 22),
                    Obx(() {
                      final reportData = [
                        {
                          'icon': Icons.people_outline,
                          'value': '${controller.totalUsers}',
                          'label': 'Total Users',
                          'color': const Color(0xFF625BFF),
                        },
                        {
                          'icon': Icons.apartment,
                          'value': '${controller.totalProperties}',
                          'label': 'Total Properties',
                          'color': const Color(0xFF8B5CF6),
                        },
                        {
                          'icon': Icons.key_outlined,
                          'value': '${controller.activeRentals}',
                          'label': 'Active Rentals',
                          'color': const Color(0xFFFFA000),
                        },
                        {
                          'icon': Icons.calendar_today_outlined,
                          'value': '${controller.totalVisits}',
                          'label': 'Total Visits',
                          'color': const Color(0xFF22C55E),
                        },
                        {
                          'icon': Icons.pending_actions,
                          'value': '${controller.pendingProperties}',
                          'label': 'Pending Approvals',
                          'color': const Color(0xFFFF8A35),
                        },
                        {
                          'icon': Icons.confirmation_num_outlined,
                          'value': '${controller.openTickets}',
                          'label': 'Open Tickets',
                          'color': const Color(0xFFFF5B68),
                        },
                      ];

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: reportData.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 132,
                        ),
                        itemBuilder: (context, index) {
                          final item = reportData[index];
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(27),
                              border: Border.all(
                                color: const Color(0xFFF0F1F5),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  item['icon'] as IconData,
                                  color: item['color'] as Color,
                                  size: 23,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item['value'] as String,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF20202C),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Text(
                                      item['label'] as String,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF555568),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }),
                    const SizedBox(height: 22),
                    Obx(
                      () => _statusOverviewCard(
                        title: 'Visits Overview',
                        total: controller.totalVisits,
                        counts: controller.visitStatusCounts,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(
                      () => _statusOverviewCard(
                        title: 'Rental Requests Overview',
                        total: controller.totalRentalRequests,
                        counts: controller.rentalRequestStatusCounts,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Obx(() {
                      final counts = controller.weekdayUserCounts;
                      final maxCount = counts.fold<int>(
                        1,
                        (prev, val) => val > prev ? val : prev,
                      );
                      final peakIndex = counts.indexOf(
                        counts.reduce((a, b) => a >= b ? a : b),
                      );

                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: const Color(0xFFF0F1F5)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'User Signups (By Weekday)',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF20202C),
                                    ),
                                  ),
                                ),
                                Text(
                                  '+${controller.periodUsers} in period',
                                  style: const TextStyle(
                                    color: Color(0xFF625BFF),
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              height: 135,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: List.generate(7, (index) {
                                  final value = counts[index];
                                  final barHeight =
                                      20.0 + (value / maxCount) * 95.0;

                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Text(
                                            '$value',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            height: barHeight,
                                            decoration: BoxDecoration(
                                              color: index == peakIndex
                                                  ? AppColors.reportsPrimary
                                                  : const Color(0xFFE7E7F8),
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                top: Radius.circular(4),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: _days
                                  .map(
                                    (d) => Text(
                                      d,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AdminBottomNav(
        currentIndex: 3,
        activeColor: AppColors.reportsPrimary,
      ),
    );
  }

  Widget _statusOverviewCard({
    required String title,
    required int total,
    required Map<String, int> counts,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF0F1F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              Text(
                'Total: $total',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.reportsPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _statusPill('Pending', counts['pending'] ?? 0, Colors.orange),
              _statusPill('Approved', counts['approved'] ?? 0, Colors.green),
              _statusPill('Rejected', counts['rejected'] ?? 0, Colors.red),
              _statusPill('Cancelled', counts['cancelled'] ?? 0, Colors.grey),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusPill(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
