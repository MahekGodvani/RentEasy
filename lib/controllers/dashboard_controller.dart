import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/repositories/dashboard_repository.dart';

class DashboardController extends GetxController {
  static DashboardController get instance => Get.find();

  final DashboardRepository _repo = DashboardRepository.instance;

  final isLoading = true.obs;
  final totalUsersCount = 0.obs;
  final totalTenantsCount = 0.obs;
  final totalOwnersCount = 0.obs;
  final totalPropertiesCount = 0.obs;
  final approvedPropertiesCount = 0.obs;
  final pendingPropertiesCount = 0.obs;
  final activeRentalsCount = 0.obs;
  final totalVisitsCount = 0.obs;
  final pendingVisitsCount = 0.obs;
  final openTicketsCount = 0.obs;

  final pendingProperties = <Map<String, dynamic>>[].obs;
  final recentTickets = <Map<String, dynamic>>[].obs;
  final recentActivities = <Map<String, dynamic>>[].obs;

  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
      _subscriptions = [];

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _latestUsers = [];
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _latestProperties = [];
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _latestVisits = [];

  @override
  void onInit() {
    super.onInit();
    _listenToStreams();
  }

  void _listenToStreams() {
    _subscriptions.add(
      _repo.streamUsers().listen((snapshot) {
        _latestUsers = snapshot.docs;
        totalUsersCount.value = snapshot.docs.length;
        totalTenantsCount.value = snapshot.docs
            .where((d) => (d.data()['role'] ?? '').toString().toLowerCase() == 'tenant')
            .length;
        totalOwnersCount.value = snapshot.docs
            .where((d) => (d.data()['role'] ?? '').toString().toLowerCase() == 'owner')
            .length;
        _rebuildRecentActivities();
        isLoading.value = false;
      }),
    );

    _subscriptions.add(
      _repo.streamProperties().listen((snapshot) {
        _latestProperties = snapshot.docs;
        totalPropertiesCount.value = snapshot.docs.length;

        final pending = <Map<String, dynamic>>[];
        int approved = 0;

        for (final doc in snapshot.docs) {
          final data = doc.data();
          final status =
              (data['approvalStatus'] ?? 'pending').toString().toLowerCase();
          if (status == 'approved') {
            approved++;
          } else if (status == 'pending') {
            pending.add({
              'id': doc.id,
              'title': (data['title'] ?? 'Untitled Property').toString(),
              'ownerName': (data['ownerName'] ?? 'Owner').toString(),
              'propertyType': (data['propertyType'] ?? 'Property').toString(),
              'createdAt': data['createdAt'],
            });
          }
        }

        approvedPropertiesCount.value = approved;
        pendingPropertiesCount.value = pending.length;
        pendingProperties.assignAll(pending.take(5).toList());
        _rebuildRecentActivities();
        isLoading.value = false;
      }),
    );

    _subscriptions.add(
      _repo.streamSupportTickets().listen((snapshot) {
        int openCount = 0;
        final tickets = <Map<String, dynamic>>[];

        for (final doc in snapshot.docs) {
          final data = doc.data();
          final status = (data['status'] ?? 'open').toString().toLowerCase();
          if (status != 'resolved') {
            openCount++;
          }
          tickets.add({
            'id': doc.id,
            'subject': (data['subject'] ?? 'Support Ticket').toString(),
            'fullName': (data['fullName'] ?? 'User').toString(),
            'status': status,
            'createdAt': data['createdAt'],
          });
        }

        tickets.sort((a, b) => _compareTimestamps(b['createdAt'], a['createdAt']));
        openTicketsCount.value = openCount;
        recentTickets.assignAll(tickets.take(4).toList());
      }),
    );

    _subscriptions.add(
      _repo.streamRentalRequests().listen((snapshot) {
        activeRentalsCount.value = snapshot.docs
            .where((d) =>
                (d.data()['status'] ?? '').toString().toLowerCase() ==
                'approved')
            .length;
      }),
    );

    _subscriptions.add(
      _repo.streamVisits().listen((snapshot) {
        _latestVisits = snapshot.docs;
        totalVisitsCount.value = snapshot.docs.length;
        pendingVisitsCount.value = snapshot.docs
            .where((d) =>
                (d.data()['status'] ?? '').toString().toLowerCase() ==
                'pending')
            .length;
        _rebuildRecentActivities();
      }),
    );
  }

  void _rebuildRecentActivities() {
    final items = <Map<String, dynamic>>[];

    for (final doc in _latestUsers.take(3)) {
      final d = doc.data();
      final role = (d['role'] ?? 'user').toString();
      items.add({
        'icon': Icons.person_add_alt_1,
        'color': Colors.blue,
        'title': 'New $role registered',
        'subtitle': (d['fullName'] ?? d['email'] ?? 'New user').toString(),
        'time': _formatRelativeTime(d['createdAt']),
        'rawTime': d['createdAt'],
      });
    }

    for (final doc in _latestProperties.take(3)) {
      final d = doc.data();
      final status = (d['approvalStatus'] ?? 'pending').toString();
      items.add({
        'icon': Icons.home_work_outlined,
        'color': status == 'approved' ? Colors.green : Colors.orange,
        'title': 'Property $status',
        'subtitle': (d['title'] ?? 'Property listing').toString(),
        'time': _formatRelativeTime(d['createdAt']),
        'rawTime': d['createdAt'],
      });
    }

    for (final doc in _latestVisits.take(2)) {
      final d = doc.data();
      items.add({
        'icon': Icons.calendar_today_outlined,
        'color': Colors.purple,
        'title': 'Visit ${(d['status'] ?? 'scheduled').toString()}',
        'subtitle': (d['propertyTitle'] ?? 'Property visit').toString(),
        'time': _formatRelativeTime(d['createdAt']),
        'rawTime': d['createdAt'],
      });
    }

    items.sort((a, b) => _compareTimestamps(b['rawTime'], a['rawTime']));
    recentActivities.assignAll(items.take(5).toList());
  }

  int _compareTimestamps(dynamic a, dynamic b) {
    final dtA = _toDateTime(a);
    final dtB = _toDateTime(b);
    return dtA.compareTo(dtB);
  }

  DateTime _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime(1970);
    return DateTime(1970);
  }

  String _formatRelativeTime(dynamic value) {
    if (value == null) return 'Recently';
    final dt = _toDateTime(value);
    if (dt.year <= 1970) return 'Recently';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    return '${diff.inDays} d ago';
  }

  Future<void> approveProperty(String propertyId, String title) async {
    try {
      await _repo.updatePropertyApprovalStatus(
        propertyId: propertyId,
        approvalStatus: 'approved',
      );
      Get.snackbar(
        'Property Approved',
        '$title is now live in the Tenant App.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to approve property: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    }
  }

  Future<void> rejectProperty(String propertyId, String title) async {
    try {
      await _repo.updatePropertyApprovalStatus(
        propertyId: propertyId,
        approvalStatus: 'rejected',
      );
      Get.snackbar(
        'Property Rejected',
        '$title has been rejected.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to reject property: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    }
  }

  @override
  void onClose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    super.onClose();
  }
}
