import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/support_ticket_model.dart';
import '../../data/repositories/support_ticket_repository.dart';

class SupportTicketController extends GetxController {
  static SupportTicketController get instance => Get.find();

  final SupportTicketRepository _repo = SupportTicketRepository.instance;

  final selectedTab = 1.obs; // 0: All, 1: Open / Pending, 2: Resolved
  final isLoading = true.obs;
  final allTickets = <SupportTicketModel>[].obs;
  final updatingIds = <String>{}.obs;

  StreamSubscription<List<SupportTicketModel>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _subscription = _repo.streamAllTickets().listen(
      (list) {
        allTickets.assignAll(list);
        isLoading.value = false;
      },
      onError: (error) {
        isLoading.value = false;
        Get.snackbar(
          'Error',
          'Failed to load support tickets: $error',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
        );
      },
    );
  }

  List<SupportTicketModel> get visibleTickets {
    switch (selectedTab.value) {
      case 1:
        return allTickets.where((t) => !t.isResolved).toList();
      case 2:
        return allTickets.where((t) => t.isResolved).toList();
      default:
        return allTickets;
    }
  }

  int countForTab(int tab) {
    switch (tab) {
      case 1:
        return allTickets.where((t) => !t.isResolved).length;
      case 2:
        return allTickets.where((t) => t.isResolved).length;
      default:
        return allTickets.length;
    }
  }

  void selectTab(int index) {
    selectedTab.value = index;
  }

  Future<void> markResolved(SupportTicketModel ticket) async {
    if (ticket.isResolved || updatingIds.contains(ticket.id)) return;
    updatingIds.add(ticket.id);
    try {
      await _repo.markResolved(ticket.id);
      Get.snackbar(
        'Ticket Resolved',
        '${ticket.subject} marked as resolved.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        'Could not resolve ticket: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      updatingIds.remove(ticket.id);
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
