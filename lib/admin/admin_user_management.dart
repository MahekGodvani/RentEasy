import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/user_controller.dart';
import '../core/constants/app_colors.dart';
import '../data/models/user_model.dart';
import 'admin_profile.dart';
import 'widgets/admin_bottom_nav.dart';

class AdminUserManagement extends StatelessWidget {
  const AdminUserManagement({super.key});

  void _showUserDetails(BuildContext context, UserModel user) {
    final createdText = user.createdAt != null
        ? '${user.createdAt!.day}/${user.createdAt!.month}/${user.createdAt!.year}'
        : 'N/A';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _avatar(user, radius: 28),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.role.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.usersPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Divider(),
                _detailRow('UID', user.uid),
                _detailRow('Email', user.email.isEmpty ? 'N/A' : user.email),
                _detailRow(
                  'Phone',
                  user.phoneNumber.isEmpty ? 'N/A' : user.phoneNumber,
                ),
                _detailRow('City', user.city.isEmpty ? 'N/A' : user.city),
                _detailRow('Gender', user.gender.isEmpty ? 'N/A' : user.gender),
                _detailRow('DOB', user.dob.isEmpty ? 'N/A' : user.dob),
                _detailRow(
                  'Assigned Property',
                  user.assignedPropertyId.isEmpty
                      ? 'None'
                      : user.assignedPropertyId,
                ),
                _detailRow('Wishlist Items', '${user.wishlist.length}'),
                _detailRow('Joined', createdText),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(UserModel user, {double radius = 25}) {
    if (user.profilePicture.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFE9E7FF),
        backgroundImage: NetworkImage(user.profilePicture),
        onBackgroundImageError: (_, _) {},
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFE9E7FF),
      child: Text(
        user.initials,
        style: const TextStyle(
          color: AppColors.usersPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.usersPrimary,
          ),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'User Management',
          style: TextStyle(
            color: Color(0xFF202033),
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const AdminProfile()),
            icon: const Icon(Icons.person, color: AppColors.usersPrimary),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Total',
                        '${controller.totalCount}',
                        AppColors.usersPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        'Tenants',
                        '${controller.tenantsCount}',
                        Colors.green.shade700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        'Owners',
                        '${controller.ownersCount}',
                        Colors.brown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TextField(
                controller: controller.searchController,
                onChanged: controller.updateSearch,
                decoration: InputDecoration(
                  hintText: 'Search users by name, email, phone, or city...',
                  hintStyle: const TextStyle(fontSize: 12),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 42,
              child: Obx(() {
                final selected = controller.selectedFilter.value;
                return ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  children: [
                    _filterChip('All', 0, selected, controller),
                    _filterChip('Tenants', 1, selected, controller),
                    _filterChip('Owners', 2, selected, controller),
                  ],
                );
              }),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'REGISTERED USERS',
                  style: TextStyle(
                    color: Color(0xFF77778B),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                final users = controller.filteredUsers;
                if (users.isEmpty) {
                  return const Center(
                    child: Text(
                      'No users found',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final isOwner = user.role == 'owner';

                    return InkWell(
                      borderRadius: BorderRadius.circular(25),
                      onTap: () => _showUserDetails(context, user),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: const Color(0xFFF0F0F5),
                          ),
                        ),
                        child: Row(
                          children: [
                            _avatar(user),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 6,
                                    children: [
                                      Text(
                                        user.fullName,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isOwner
                                              ? const Color(0xFFFFF0DF)
                                              : const Color(0xFFEDE7FF),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          user.role.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: isOwner
                                                ? Colors.brown
                                                : AppColors.usersPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    user.email.isNotEmpty
                                        ? user.email
                                        : user.phoneNumber,
                                    style: const TextStyle(
                                      color: Color(0xFF77778B),
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (user.city.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.blueGrey
                                            .withValues(alpha: 0.09),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        user.city,
                                        style: const TextStyle(
                                          color: Colors.blueGrey,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: Color(0xFF88889A),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AdminBottomNav(
        currentIndex: 2,
        activeColor: AppColors.usersPrimary,
      ),
    );
  }

  Widget _summaryCard(String title, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EEFC),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF555568),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(
    String label,
    int index,
    int selectedFilter,
    UserController controller,
  ) {
    final selected = selectedFilter == index;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => controller.selectFilter(index),
        selectedColor: AppColors.usersPrimary,
        backgroundColor: const Color(0xFFE9E7F3),
        labelStyle: TextStyle(
          color: selected ? Colors.white : const Color(0xFF454557),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        side: BorderSide.none,
      ),
    );
  }
}
