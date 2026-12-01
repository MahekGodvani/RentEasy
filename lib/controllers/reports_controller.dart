import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../data/repositories/reports_repository.dart';

class ReportsController extends GetxController {
  static ReportsController get instance => Get.find();

  final ReportsRepository _repo = ReportsRepository.instance;

  final selectedPeriod = 2.obs; // 0: Today, 1: This Week, 2: This Month
  final isLoading = true.obs;

  final _users = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;
  final _properties = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;
  final _tickets = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;
  final _visits = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;
  final _rentalRequests = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;

  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
      _subscriptions = [];

  @override
  void onInit() {
    super.onInit();
    _subscriptions.add(
      _repo.streamUsers().listen((s) {
        _users.assignAll(s.docs);
        isLoading.value = false;
      }),
    );
    _subscriptions.add(
      _repo.streamProperties().listen((s) {
        _properties.assignAll(s.docs);
        isLoading.value = false;
      }),
    );
    _subscriptions.add(
      _repo.streamSupportTickets().listen((s) => _tickets.assignAll(s.docs)),
    );
    _subscriptions.add(
      _repo.streamVisits().listen((s) => _visits.assignAll(s.docs)),
    );
    _subscriptions.add(
      _repo.streamRentalRequests().listen(
            (s) => _rentalRequests.assignAll(s.docs),
          ),
    );
  }

  void selectPeriod(int index) {
    selectedPeriod.value = index;
  }

  DateTime get _periodCutoff {
    final now = DateTime.now();
    switch (selectedPeriod.value) {
      case 0:
        return DateTime(now.year, now.month, now.day);
      case 1:
        return now.subtract(const Duration(days: 7));
      default:
        return now.subtract(const Duration(days: 30));
    }
  }

  bool _inPeriod(dynamic createdAt) {
    if (createdAt == null) return true;
    DateTime? dt;
    if (createdAt is Timestamp) {
      dt = createdAt.toDate();
    } else if (createdAt is String) {
      dt = DateTime.tryParse(createdAt);
    }
    if (dt == null) return true;
    return dt.isAfter(_periodCutoff);
  }

  int get totalUsers => _users.length;
  int get periodUsers =>
      _users.where((d) => _inPeriod(d.data()['createdAt'])).length;

  int get totalProperties => _properties.length;
  int get pendingProperties => _properties
      .where(
        (d) =>
            (d.data()['approvalStatus'] ?? 'pending')
                .toString()
                .toLowerCase() ==
            'pending',
      )
      .length;

  int get activeRentals => _rentalRequests
      .where(
        (d) =>
            (d.data()['status'] ?? '').toString().toLowerCase() == 'approved',
      )
      .length;

  int get openTickets => _tickets
      .where(
        (d) =>
            (d.data()['status'] ?? 'open').toString().toLowerCase() !=
            'resolved',
      )
      .length;

  int get totalVisits => _visits.length;
  int get totalRentalRequests => _rentalRequests.length;

  Map<String, int> get visitStatusCounts => _statusBreakdown(_visits);
  Map<String, int> get rentalRequestStatusCounts =>
      _statusBreakdown(_rentalRequests);

  Map<String, int> _statusBreakdown(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final counts = <String, int>{
      'pending': 0,
      'approved': 0,
      'rejected': 0,
      'cancelled': 0,
    };
    for (final doc in docs) {
      final status =
          (doc.data()['status'] ?? 'pending').toString().toLowerCase();
      counts[status] = (counts[status] ?? 0) + 1;
    }
    return counts;
  }

  List<int> get weekdayUserCounts {
    final counts = List<int>.filled(7, 0);
    for (final doc in _users) {
      final raw = doc.data()['createdAt'];
      if (raw is Timestamp) {
        final weekday = raw.toDate().weekday; // 1 (Mon) .. 7 (Sun)
        counts[weekday - 1]++;
      }
    }
    return counts;
  }

  @override
  void onClose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    super.onClose();
  }
}
