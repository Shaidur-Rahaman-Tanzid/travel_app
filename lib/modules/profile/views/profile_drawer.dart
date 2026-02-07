import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:travel_app/modules/auth/controllers/auth_controller.dart';
import 'package:travel_app/modules/profile/controllers/profile_controller.dart';
import 'package:travel_app/routes/app_routes.dart';

class ProfileDrawer extends StatelessWidget {
  const ProfileDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final profileController = Get.find<ProfileController>();
    final authController = Get.find<AuthController>();

    return Drawer(
      child: Container(
        color: Colors.white,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Simple Header with profile info
              Container(
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.blue.shade500,
                      Colors.purple.shade600,
                    ],
                  ),
                ),
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  bottom: 24,
                  left: 16,
                  right: 16,
                ),
                child: Obx(() {
                  final user = profileController.user.value;
                  final authUser = authController.user.value;
                  
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Simple circular profile photo
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: Colors.white,
                            width: 3,
                          ),
                        ),
                        child: user?.profilePhotoUrl != null &&
                                user!.profilePhotoUrl!.isNotEmpty
                            ? _buildProfileImage(user.profilePhotoUrl!)
                            : Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(
                              color: Colors.white,
                              width: 3,
                            ),
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Name
                      Text(
                        user?.fullName ??
                            authUser?.email?.split('@').first ??
                            'User',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Email
                      Text(
                        user?.email ?? authUser?.email ?? '',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  );
                }),
              ),

              // Simple menu items
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    _buildSimpleMenuItem(
                      icon: Icons.person_outline,
                      title: 'Edit Profile',
                      onTap: () {
                        Get.back();
                        Get.toNamed('/profile-edit');
                      },
                    ),
                    _buildSimpleMenuItem(
                      icon: Icons.flight_takeoff_outlined,
                      title: 'My Trips',
                      onTap: () {
                        Get.back();
                        Get.toNamed('/my-trips');
                      },
                    ),
                    _buildSimpleMenuItem(
                      icon: Icons.bookmark_outline,
                      title: 'Saved Destinations',
                      onTap: () {
                        Get.back();
                        Get.toNamed('/saved-destinations');
                      },
                    ),
                    // Admin only - Add Destination option
                    Obx(() {
                      final authUser = authController.user.value;
                      final isAdmin =
                          authUser?.email == 'dinmohammadalamin123@gmail.com';

                      if (isAdmin) {
                        return Column(
                          children: [
                            const Divider(height: 24, indent: 16, endIndent: 16),
                            _buildSimpleMenuItem(
                              icon: Icons.add_location_alt_outlined,
                              title: 'Add Destination (Admin)',
                              color: Colors.purple.shade600,
                              onTap: () {
                                Get.back();
                                Get.toNamed(AppRoutes.addDestination);
                              },
                            ),
                            // _buildSimpleMenuItem(
                            //   icon: Icons.hotel,
                            //   title: 'Hotels',
                            //   color: Colors.purple.shade600,
                            //   onTap: () {
                            //     Get.back();
                            //     Get.toNamed(AppRoutes.hotels);
                            //   },
                            // ),
                            const Divider(height: 24, indent: 16, endIndent: 16),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    _buildSimpleMenuItem(
                      icon: Icons.hotel_outlined,
                      title: 'Hotels',
                      onTap: () {
                        Get.back();
                        Get.toNamed(AppRoutes.hotels);
                      },
                    ),
                    _buildSimpleMenuItem(
                      icon: Icons.flight_outlined,
                      title: 'Transportation',
                      onTap: () {
                        Get.back();
                        Get.toNamed(AppRoutes.transportations);
                      },
                    ),
                    _buildSimpleMenuItem(
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      onTap: () {
                        Get.back();
                        Get.toNamed('/settings');
                      },
                    ),
                    _buildSimpleMenuItem(
                      icon: Icons.help_outline,
                      title: 'Help & Support',
                      onTap: () {
                        Get.back();
                        Get.toNamed('/help-support');
                      },
                    ),
                    const Divider(height: 24, indent: 16, endIndent: 16),
                    _buildSimpleMenuItem(
                      icon: Icons.logout_outlined,
                      title: 'Logout',
                      color: Colors.red,
                      onTap: () {
                        Get.back();
                        _showLogoutDialog();
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSimpleMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = Colors.black87,
  }) {
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey.shade400,
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
    );
  }

  void _showLogoutDialog() {
    final authController = Get.find<AuthController>();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              authController.logout();
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// Build profile image - handles both local file paths and network URLs
  Widget _buildProfileImage(String imagePath) {
    return ClipOval(
      child: imagePath.startsWith('/')
          ? Image.file(
              File(imagePath),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.person,
                  size: 40,
                  color: Colors.grey,
                );
              },
            )
          : Image.network(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.person,
                  size: 40,
                  color: Colors.grey,
                );
              },
            ),
    );
  }
}
