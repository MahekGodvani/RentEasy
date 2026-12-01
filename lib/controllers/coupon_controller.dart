import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/coupon_model.dart';
import '../../data/repositories/coupon_repository.dart';

class CouponController extends GetxController {
  static CouponController get instance => Get.find();

  final CouponRepository _repo = CouponRepository.instance;

  final formKey = GlobalKey<FormState>();
  final codeController = TextEditingController();
  final discountController = TextEditingController();

  final isLoading = true.obs;
  final isCreating = false.obs;
  final coupons = <CouponModel>[].obs;
  final updatingCodes = <String>{}.obs;

  StreamSubscription<List<CouponModel>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _subscription = _repo.streamCoupons().listen(
      (list) {
        coupons.assignAll(list);
        isLoading.value = false;
      },
      onError: (error) {
        isLoading.value = false;
        Get.snackbar(
          'Error',
          'Failed to load coupons: $error',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
        );
      },
    );
  }

  Future<void> createCoupon() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isCreating.value = true;
    try {
      final code = codeController.text.trim().toUpperCase();
      final discount = discountController.text.trim();
      await _repo.createCoupon(code: code, discountPercent: discount);
      codeController.clear();
      discountController.clear();
      Get.back();
      Get.snackbar(
        'Coupon Created',
        '$code is now active for tenants.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Create Failed',
        'Could not create coupon: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isCreating.value = false;
    }
  }

  Future<void> toggleCoupon(CouponModel coupon) async {
    if (updatingCodes.contains(coupon.code)) return;
    updatingCodes.add(coupon.code);
    final nextValue = !coupon.isActive;
    try {
      await _repo.toggleCoupon(code: coupon.code, isActive: nextValue);
      Get.snackbar(
        nextValue ? 'Coupon Activated' : 'Coupon Deactivated',
        '${coupon.code} is now ${nextValue ? 'active' : 'inactive'}.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor:
            nextValue ? Colors.green.shade600 : Colors.orange.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        'Could not update ${coupon.code}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      updatingCodes.remove(coupon.code);
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    codeController.dispose();
    discountController.dispose();
    super.onClose();
  }
}
