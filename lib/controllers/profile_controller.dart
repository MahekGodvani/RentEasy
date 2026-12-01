import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/seed_repository.dart';
import 'auth_controller.dart';

class ProfileController extends GetxController {
  static ProfileController get instance => Get.find();

  final nameController = TextEditingController();
  final emailController = TextEditingController();

  final adminName = 'Admin'.obs;
  final adminEmail = ''.obs;
  final isEditing = false.obs;
  final isSaving = false.obs;
  final isSeeding = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final user = AuthRepository.instance.currentUser;
    if (user == null) return;

    adminEmail.value = user.email ?? '';
    emailController.text = adminEmail.value;

    String resolvedName = user.displayName ?? '';
    if (resolvedName.isEmpty) {
      final profile = await AuthRepository.instance.fetchUserProfile(user.uid);
      resolvedName = (profile?['fullName'] ?? '').toString();
    }

    adminName.value = resolvedName.isNotEmpty ? resolvedName : 'Admin';
    nameController.text = adminName.value;
  }

  void toggleEditing() {
    if (isEditing.value) {
      saveProfile();
    } else {
      isEditing.value = true;
    }
  }

  Future<void> saveProfile() async {
    final newName = nameController.text.trim();
    if (newName.isEmpty) {
      Get.snackbar(
        'Validation',
        'Full name cannot be empty.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
      return;
    }

    isSaving.value = true;
    try {
      await AuthRepository.instance.updateAdminName(newName);
      adminName.value = newName;
      isEditing.value = false;
      Get.snackbar(
        'Profile Updated',
        'Admin display name updated.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        'Could not update profile: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> sendPasswordReset() async {
    final email = adminEmail.value;
    if (email.isEmpty) return;
    try {
      await AuthRepository.instance.sendPasswordResetEmail(email);
      Get.snackbar(
        'Password Reset',
        'Password reset link sent to $email.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to send reset link: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    }
  }

  Future<void> seedSampleData() async {
    if (isSeeding.value) return;
    isSeeding.value = true;
    try {
      final result = await SeedRepository.instance.seedSampleData();
      Get.snackbar(
        'Seed Complete',
        'Added ${result['added']} sample records (${result['skipped']} already existed).',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Seed Failed',
        'Could not seed sample data: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isSeeding.value = false;
    }
  }

  Future<void> logout() async {
    if (Get.isRegistered<AuthController>()) {
      await AuthController.instance.logout();
    } else {
      await AuthRepository.instance.signOut();
      Get.back();
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    super.onClose();
  }
}
