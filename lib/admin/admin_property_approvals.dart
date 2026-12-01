import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/property_controller.dart';
import '../core/constants/app_colors.dart';
import '../data/models/property_model.dart';
import 'admin_profile.dart';
import 'widgets/admin_bottom_nav.dart';

class PropertyApprovals extends StatelessWidget {
  const PropertyApprovals({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PropertyController());

    return Scaffold(
      backgroundColor: const Color(0xFFFCFAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCFAFF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back, color: AppColors.approvalsPrimary),
        ),
        title: const Text(
          'Property Approvals',
          style: TextStyle(
            color: AppColors.dark,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const AdminProfile()),
            icon: const Icon(
              Icons.person_outline,
              color: AppColors.approvalsPrimary,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: Obx(() {
              // Touch selectedTab and allProperties so GetX tracks both.
              final currentTab = controller.selectedTab.value;
              controller.allProperties.length;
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
                    'Pending (${controller.countForTab(1)})',
                    1,
                    currentTab,
                    controller,
                  ),
                  const SizedBox(width: 10),
                  _tabButton(
                    'Approved (${controller.countForTab(2)})',
                    2,
                    currentTab,
                    controller,
                  ),
                  const SizedBox(width: 10),
                  _tabButton(
                    'Rejected (${controller.countForTab(3)})',
                    3,
                    currentTab,
                    controller,
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final list = controller.visibleProperties;
              if (list.isEmpty) {
                return const Center(
                  child: Text(
                    'No properties found',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  return _propertyCard(list[index], controller);
                },
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: const AdminBottomNav(
        currentIndex: 1,
        activeColor: AppColors.approvalsPrimary,
      ),
    );
  }

  Widget _tabButton(
    String title,
    int index,
    int currentTab,
    PropertyController controller,
  ) {
    final selected = currentTab == index;

    return GestureDetector(
      onTap: () => controller.selectTab(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.approvalsPrimary
              : const Color(0xFFE9E7F4),
          borderRadius: BorderRadius.circular(28),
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

  Widget _propertyCard(
    PropertyModel property,
    PropertyController controller,
  ) {
    final status = property.approvalStatus;
    final isPending = status == 'pending';
    final isApproved = status == 'approved';

    final statusColor = isPending
        ? Colors.orange.shade800
        : isApproved
            ? Colors.green.shade700
            : Colors.red.shade700;

    final formattedDate = property.createdAt != null
        ? '${property.createdAt!.day}/${property.createdAt!.month}/${property.createdAt!.year}'
        : 'N/A';

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEDEAF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              if (property.heroImage.isNotEmpty)
                Image.network(
                  property.heroImage,
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _imageFallback(),
                )
              else
                _imageFallback(),
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Obx(() {
                  final busy = controller.updatingIds.contains(property.id);
                  return Material(
                    color: property.isFeatured
                        ? Colors.amber.shade700
                        : Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(24),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: busy
                          ? null
                          : () => controller.toggleFeatured(property),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              property.isFeatured
                                  ? Icons.star
                                  : Icons.star_border,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              property.isFeatured ? 'Featured' : 'Feature',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  property.title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF55546A),
                      size: 19,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        property.location,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF55546A),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 10,
                  children: [
                    _detailItem(
                      Icons.payments_outlined,
                      '₹${property.price}/mo',
                    ),
                    _detailItem(
                      Icons.apartment_outlined,
                      property.propertyType,
                    ),
                    if (property.roomType.isNotEmpty)
                      _detailItem(Icons.bed_outlined, property.roomType),
                    if (property.genderPreference.isNotEmpty)
                      _detailItem(
                        Icons.people_outline,
                        property.genderPreference,
                      ),
                    _detailItem(Icons.calendar_month_outlined, formattedDate),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F2FD),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE7DFF6)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 21,
                            backgroundColor: Color(0xFFE4E0FF),
                            child: Icon(
                              Icons.person_outline,
                              color: AppColors.approvalsPrimary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  property.ownerName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.dark,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.verified,
                                      color: AppColors.approvalsPrimary,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      property.ownerPhone.isNotEmpty
                                          ? property.ownerPhone
                                          : 'OWNER DETAILS',
                                      style: const TextStyle(
                                        color: AppColors.approvalsPrimary,
                                        fontSize: 11,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _verificationRow(
                        '${property.bedrooms} Bed • ${property.bathrooms} Bath • ${property.areaSqFt} sq.ft',
                      ),
                      _verificationRow(
                        'Furnished: ${property.isFurnished ? 'Yes' : 'No'} • Parking: ${property.hasParking ? 'Yes' : 'No'}',
                      ),
                      if (property.availability.isNotEmpty)
                        _verificationRow(
                          'Availability: ${property.availability}',
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Obx(() {
                  final busy = controller.updatingIds.contains(property.id);
                  return Row(
                    children: [
                      if (status != 'rejected')
                        Expanded(
                          child: OutlinedButton(
                            onPressed: busy
                                ? null
                                : () => controller.rejectProperty(property),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Reject'),
                          ),
                        ),
                      if (status != 'rejected' && status != 'approved')
                        const SizedBox(width: 12),
                      if (status != 'approved')
                        Expanded(
                          child: ElevatedButton(
                            onPressed: busy
                                ? null
                                : () => controller.approveProperty(property),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.approvalsPrimary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Approve'),
                          ),
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      height: 210,
      width: double.infinity,
      color: const Color(0xFFECEAF5),
      child: const Icon(
        Icons.home_work_outlined,
        size: 60,
        color: AppColors.approvalsPrimary,
      ),
    );
  }

  Widget _detailItem(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.approvalsPrimary, size: 18),
        const SizedBox(width: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 13, color: AppColors.dark),
        ),
      ],
    );
  }

  Widget _verificationRow(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: Colors.green,
            size: 17,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF494756),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
