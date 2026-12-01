import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/coupon_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/validators/app_validators.dart';
import '../data/models/coupon_model.dart';

class AdminCoupons extends StatelessWidget {
  const AdminCoupons({super.key});

  void _showCreateDialog(BuildContext context, CouponController controller) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Create Rent Coupon'),
        content: Form(
          key: controller.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: controller.codeController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Coupon Code (e.g. RENT10)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => AppValidators.validateNotEmpty(v, 'a code'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: controller.discountController,
                decoration: const InputDecoration(
                  labelText: 'Discount (e.g. 10%)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    AppValidators.validateNotEmpty(v, 'discount percent'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          Obx(
            () => ElevatedButton(
              onPressed:
                  controller.isCreating.value ? null : controller.createCoupon,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: controller.isCreating.value
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Create'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CouponController());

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
          'Rent Coupons',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _showCreateDialog(context, controller),
        icon: const Icon(Icons.add),
        label: const Text('New Coupon'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = controller.coupons;
        if (list.isEmpty) {
          return const Center(
            child: Text(
              'No coupons created yet. Tap + New Coupon to add one.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
          itemCount: list.length,
          itemBuilder: (context, index) =>
              _couponCard(list[index], controller),
        );
      }),
    );
  }

  Widget _couponCard(CouponModel coupon, CouponController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_offer_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coupon.code,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${coupon.discountPercent} off rent',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.blueGrey,
                  ),
                ),
              ],
            ),
          ),
          Obx(() {
            final busy = controller.updatingCodes.contains(coupon.code);
            return Switch(
              value: coupon.isActive,
              activeThumbColor: AppColors.primary,
              onChanged: busy ? null : (_) => controller.toggleCoupon(coupon),
            );
          }),
        ],
      ),
    );
  }
}
