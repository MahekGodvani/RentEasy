import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/support_ticket_controller.dart';
import '../core/constants/app_colors.dart';
import '../data/models/support_ticket_model.dart';

class AdminSupportTickets extends StatelessWidget {
  const AdminSupportTickets({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SupportTicketController());

    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
        ),
        title: const Text(
          'Support Tickets',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: Obx(() {
              final currentTab = controller.selectedTab.value;
              controller.allTickets.length;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _tabButton(
                    'All (${controller.countForTab(0)})',
                    0,
                    currentTab,
                    controller,
                  ),
                  const SizedBox(width: 10),
                  _tabButton(
                    'Open (${controller.countForTab(1)})',
                    1,
                    currentTab,
                    controller,
                  ),
                  const SizedBox(width: 10),
                  _tabButton(
                    'Resolved (${controller.countForTab(2)})',
                    2,
                    currentTab,
                    controller,
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final tickets = controller.visibleTickets;
              if (tickets.isEmpty) {
                return const Center(
                  child: Text(
                    'No support tickets found',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: tickets.length,
                itemBuilder: (context, index) =>
                    _ticketCard(tickets[index], controller),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(
    String title,
    int index,
    int currentTab,
    SupportTicketController controller,
  ) {
    final selected = currentTab == index;
    return GestureDetector(
      onTap: () => controller.selectTab(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : const Color(0xFFE9E7F4),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF494756),
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _ticketCard(
    SupportTicketModel ticket,
    SupportTicketController controller,
  ) {
    final Color statusColor = ticket.isResolved
        ? Colors.green.shade700
        : ticket.status == 'pending'
            ? Colors.orange.shade800
            : Colors.red.shade700;

    final dateLabel = ticket.createdAt != null
        ? '${ticket.createdAt!.day}/${ticket.createdAt!.month}/${ticket.createdAt!.year}'
        : 'N/A';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.subject,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  ticket.status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${ticket.fullName}${ticket.email.isNotEmpty ? ' • ${ticket.email}' : ''}',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.blueGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            ticket.message.isNotEmpty ? ticket.message : 'No message provided.',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.dark,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ID: ${ticket.ticketId} • $dateLabel',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              if (!ticket.isResolved)
                Obx(() {
                  final busy = controller.updatingIds.contains(ticket.id);
                  return ElevatedButton.icon(
                    onPressed:
                        busy ? null : () => controller.markResolved(ticket),
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: const Text('Mark Resolved'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ],
      ),
    );
  }
}
