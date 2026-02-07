import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_app/modules/travel/controllers/favorites_controller.dart';
import 'package:travel_app/modules/travel/controllers/settings_controller.dart';
import 'package:travel_app/modules/travel/controllers/travel_controller.dart';
import 'package:travel_app/routes/app_routes.dart';

/// App Drawer Widget - Navigation and settings
class AppDrawer extends StatelessWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final settingsController = Get.find<SettingsController>();
    final favoritesController = Get.find<FavoritesController>();

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.travel_explore, size: 48, color: Colors.white),
                const SizedBox(height: 12),
                const Text(
                  'Travel App',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Explore & Plan Your Journey',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Quick Stats
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Obx(() {
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).secondaryHeaderColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(
                          icon: Icons.favorite,
                          label: 'Favorites',
                          value: favoritesController.favorites.length.toString(),
                        ),
                        _StatItem(
                          icon: Icons.map,
                          label: 'Planned',
                          value: settingsController.tourPlanDestinations.length.toString(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (settingsController.tourPlanDestinations.isNotEmpty)
                      Column(
                        children: [
                          const Divider(),
                          Text(
                            'Tour Stats',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _StatItem(
                                icon: Icons.calendar_today,
                                label: 'Days',
                                value: settingsController.totalDays.toString(),
                                small: true,
                              ),
                              _StatItem(
                                icon: Icons.attach_money,
                                label: 'Budget',
                                value: '৳${settingsController.totalBudget.toStringAsFixed(0)}',
                                small: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                  ],
                ),
              );
            }),
          ),

          const Divider(),

          // Navigation Items
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Get.back();
              Get.offNamed(AppRoutes.home);
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('My Favorites'),
            onTap: () {
              Get.back();
              Get.toNamed(AppRoutes.favorites);
            },
          ),
          ListTile(
            leading: const Icon(Icons.hotel),
            title: const Text('Hotels'),
            onTap: () {
              Get.back();
              Get.toNamed(AppRoutes.hotels);
            },
          ),
          ListTile(
            leading: const Icon(Icons.flight),
            title: const Text('Transportation'),
            onTap: () {
              Get.back();
              Get.toNamed(AppRoutes.transportations);
            },
          ),
          ListTile(
            leading: const Icon(Icons.map),
            title: const Text('Tour Plan'),
            onTap: () {
              Get.back();
              _showTourPlanDialog();
            },
          ),

          const Divider(),

          // Budget Settings
          ExpansionTile(
            leading: const Icon(Icons.attach_money),
            title: const Text('Budget Settings'),
            children: [
              Obx(() {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Max Budget per Day',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 8),
                      Slider(
                        value: settingsController.maxBudgetPerDay.value,
                        min: 10,
                        max: 500,
                        divisions: 49,
                        label: '\$${settingsController.maxBudgetPerDay.value.toStringAsFixed(0)}',
                        onChanged: (value) {
                          settingsController.setMaxBudgetPerDay(value);
                        },
                      ),
                      Center(
                        child: Text(
                          '\$${settingsController.maxBudgetPerDay.value.toStringAsFixed(0)}/day',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),

          // Filter Options
          ExpansionTile(
            leading: const Icon(Icons.filter_list),
            title: const Text('Filter Options'),
            children: [
              Obx(() {
                return Column(
                  children: [
                    CheckboxListTile(
                      title: const Text('Show Favorites Only'),
                      value: settingsController.favoritedOnly.value,
                      onChanged: (_) => settingsController.toggleFavoritedOnly(),
                    ),
                    CheckboxListTile(
                      title: const Text('Beginner Friendly Only'),
                      value: settingsController.showOnlyBeginnerFriendly.value,
                      onChanged: (_) => settingsController.toggleBeginnerFriendly(),
                    ),
                  ],
                );
              }),
            ],
          ),

          const Divider(),

          // Theme Settings
          ExpansionTile(
            leading: const Icon(Icons.palette),
            title: const Text('Theme Settings'),
            children: [
              Obx(() {
                return Column(
                  children: [
                    RadioListTile<ThemeMode>(
                      title: const Text('Light Theme'),
                      value: ThemeMode.light,
                      groupValue: settingsController.themeMode.value,
                      onChanged: (value) {
                        if (value != null) {
                          settingsController.setThemeMode(value);
                        }
                      },
                    ),
                    RadioListTile<ThemeMode>(
                      title: const Text('Dark Theme'),
                      value: ThemeMode.dark,
                      groupValue: settingsController.themeMode.value,
                      onChanged: (value) {
                        if (value != null) {
                          settingsController.setThemeMode(value);
                        }
                      },
                    ),
                    RadioListTile<ThemeMode>(
                      title: const Text('System Default'),
                      value: ThemeMode.system,
                      groupValue: settingsController.themeMode.value,
                      onChanged: (value) {
                        if (value != null) {
                          settingsController.setThemeMode(value);
                        }
                      },
                    ),
                  ],
                );
              }),
            ],
          ),

          const Divider(),

          // About & Help
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('About'),
            onTap: () => _showAboutDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Help & Support'),
            onTap: () => _showHelpDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Get.back();
              // Navigate to settings page if needed
            },
          ),
        ],
      ),
    );
  }

  /// Show tour plan dialog
  void _showTourPlanDialog() {
    final settingsController = Get.find<SettingsController>();
    final travelController = Get.find<TravelController>();

    Get.dialog(
      AlertDialog(
        title: const Text('Your Tour Plan'),
        content: Obx(() {
          return SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (settingsController.tourPlanDestinations.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No destinations planned yet. Add them from the app!'),
                  )
                else
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Summary section
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Plan Summary',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Total Destinations',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        Text(
                                          '${settingsController.tourPlanDestinations.length}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Total Days',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        Text(
                                          '${settingsController.totalDays} days',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Budget',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        Text(
                                          '৳${settingsController.totalBudget.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Detailed destinations list
                          Text(
                            'Destinations',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Column(
                            children: settingsController.tourPlanDestinations
                                .map((destinationId) {
                              final travel = travelController.getTravelById(destinationId);
                              if (travel == null) return const SizedBox.shrink();

                              final daysPerDestination = 2;
                              final budgetPerDestination = daysPerDestination * 
                                  settingsController.maxBudgetPerDay.value;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.grey[300]!,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Destination header with remove button
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                travel.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                travel.country,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            settingsController
                                                .removeFromTourPlan(destinationId);
                                          },
                                          icon: const Icon(Icons.close, size: 18),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    // Details row
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.calendar_today,
                                                size: 14, color: Colors.blue),
                                            const SizedBox(width: 4),
                                            Text(
                                              '$daysPerDestination days',
                                              style: const TextStyle(fontSize: 11),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            const Icon(Icons.attach_money,
                                                size: 14, color: Colors.green),
                                            const SizedBox(width: 4),
                                            Text(
                                              '\$${budgetPerDestination.toStringAsFixed(0)}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            const Icon(Icons.star,
                                                size: 14, color: Colors.amber),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${travel.rating}',
                                              style: const TextStyle(fontSize: 11),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),

                          // Daily budget info
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Daily Budget',
                                  style: TextStyle(fontSize: 12),
                                ),
                                Text(
                                  '\$${settingsController.maxBudgetPerDay.value.toStringAsFixed(0)}/day',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Clear button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: settingsController.clearTourPlan,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              child: const Text(
                                'Clear All Destinations',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  /// Show about dialog
  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Travel App',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2026 Travel App. All rights reserved.',
      children: [
        const SizedBox(height: 16),
        const Text(
          'Your ultimate travel companion for discovering and planning amazing destinations around the world.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Features:',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          '• Discover beautiful travel destinations\n'
          '• Search and filter by category & budget\n'
          '• Save favorites and plan tours\n'
          '• Customize your experience\n'
          '• Works offline with beautiful images',
        ),
      ],
    );
  }

  /// Show help dialog
  void _showHelpDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Help & Support'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _HelpItem(
                title: 'How to Search?',
                description: 'Use the search bar on the home screen to find destinations by name or country.',
              ),
              _HelpItem(
                title: 'How to Filter?',
                description: 'Use category chips and budget dropdown to narrow down your choices.',
              ),
              _HelpItem(
                title: 'How to Save Favorites?',
                description: 'Tap the heart icon on any destination card to add it to your favorites.',
              ),
              _HelpItem(
                title: 'How to Plan a Tour?',
                description: 'Open the Tour Plan from the drawer to view your planned destinations and estimated budget.',
              ),
              _HelpItem(
                title: 'How to Change Theme?',
                description: 'Go to Theme Settings in the drawer to switch between light, dark, or system theme.',
              ),
              _HelpItem(
                title: 'Offline Mode?',
                description: 'The app works completely offline. Local images are used when network is unavailable.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

/// Helper widget for displaying stats in the drawer header
class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool small;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: small ? 20 : 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: small ? 12 : 14,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: small ? 10 : 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

/// Helper widget for help items
class _HelpItem extends StatelessWidget {
  final String title;
  final String description;

  const _HelpItem({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
