import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';

class UserController extends GetxController {
  static UserController get instance => Get.find();

  final UserRepository _repo = UserRepository.instance;

  final searchController = TextEditingController();
  final searchQuery = ''.obs;
  final selectedFilter = 0.obs; // 0: All, 1: Tenants, 2: Owners
  final isLoading = true.obs;
  final allUsers = <UserModel>[].obs;

  StreamSubscription<List<UserModel>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _subscription = _repo.streamAllUsers().listen(
      (list) {
        allUsers.assignAll(list);
        isLoading.value = false;
      },
      onError: (error) {
        isLoading.value = false;
        Get.snackbar(
          'Error',
          'Failed to load users: $error',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
        );
      },
    );
  }

  void updateSearch(String value) {
    searchQuery.value = value.trim().toLowerCase();
  }

  void selectFilter(int index) {
    selectedFilter.value = index;
  }

  int get totalCount => allUsers.length;
  int get tenantsCount => allUsers.where((u) => u.role == 'tenant').length;
  int get ownersCount => allUsers.where((u) => u.role == 'owner').length;

  List<UserModel> get filteredUsers {
    final query = searchQuery.value;
    final filter = selectedFilter.value;

    return allUsers.where((user) {
      final matchesFilter = filter == 0 ||
          (filter == 1 && user.role == 'tenant') ||
          (filter == 2 && user.role == 'owner');

      if (!matchesFilter) return false;
      if (query.isEmpty) return true;

      return user.fullName.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          user.phoneNumber.toLowerCase().contains(query) ||
          user.uid.toLowerCase().contains(query) ||
          user.city.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onClose() {
    _subscription?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
