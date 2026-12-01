import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/property_model.dart';
import '../../data/repositories/property_repository.dart';

class PropertyController extends GetxController {
  static PropertyController get instance => Get.find();

  final PropertyRepository _repo = PropertyRepository.instance;

  final selectedTab = 1.obs; // 0: All, 1: Pending, 2: Approved, 3: Rejected
  final isLoading = true.obs;
  final allProperties = <PropertyModel>[].obs;
  final updatingIds = <String>{}.obs;

  StreamSubscription<List<PropertyModel>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _subscription = _repo.streamAllProperties().listen(
      (list) {
        allProperties.assignAll(list);
        isLoading.value = false;
      },
      onError: (error) {
        isLoading.value = false;
        Get.snackbar(
          'Error',
          'Failed to load properties: $error',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
        );
      },
    );
  }

  List<PropertyModel> get visibleProperties {
    switch (selectedTab.value) {
      case 1:
        return allProperties
            .where((p) => p.approvalStatus == 'pending')
            .toList();
      case 2:
        return allProperties
            .where((p) => p.approvalStatus == 'approved')
            .toList();
      case 3:
        return allProperties
            .where((p) => p.approvalStatus == 'rejected')
            .toList();
      default:
        return allProperties;
    }
  }

  int countForTab(int tab) {
    switch (tab) {
      case 1:
        return allProperties.where((p) => p.approvalStatus == 'pending').length;
      case 2:
        return allProperties
            .where((p) => p.approvalStatus == 'approved')
            .length;
      case 3:
        return allProperties
            .where((p) => p.approvalStatus == 'rejected')
            .length;
      default:
        return allProperties.length;
    }
  }

  void selectTab(int index) {
    selectedTab.value = index;
  }

  Future<void> approveProperty(PropertyModel property) async {
    await _setApprovalStatus(property, 'approved');
  }

  Future<void> rejectProperty(PropertyModel property) async {
    await _setApprovalStatus(property, 'rejected');
  }

  Future<void> _setApprovalStatus(
    PropertyModel property,
    String status,
  ) async {
    if (updatingIds.contains(property.id)) return;
    updatingIds.add(property.id);
    try {
      await _repo.updateApprovalStatus(
        propertyId: property.id,
        approvalStatus: status,
      );
      Get.snackbar(
        status == 'approved' ? 'Property Approved' : 'Property Rejected',
        status == 'approved'
            ? '${property.title} is now live in the Tenant App.'
            : '${property.title} has been rejected.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor:
            status == 'approved' ? Colors.green.shade600 : Colors.orange.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        'Could not update ${property.title}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      updatingIds.remove(property.id);
    }
  }

  Future<void> toggleFeatured(PropertyModel property) async {
    if (updatingIds.contains(property.id)) return;
    updatingIds.add(property.id);
    final nextValue = !property.isFeatured;
    try {
      await _repo.toggleFeatured(
        propertyId: property.id,
        isFeatured: nextValue,
      );
      Get.snackbar(
        nextValue ? 'Marked Featured' : 'Removed from Featured',
        '${property.title} featured status updated.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.indigo.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        'Could not toggle featured status: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      updatingIds.remove(property.id);
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
