import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_app/modules/travel/controllers/settings_controller.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsController = Get.find<SettingsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Appearance',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                Obx(() {
                  return SwitchListTile(
                    title: const Text('Dark Mode'),
                    value: settingsController.themeMode.value == ThemeMode.dark,
                    onChanged: (value) {
                      settingsController.setThemeMode(
                        value ? ThemeMode.dark : ThemeMode.light,
                      );
                    },
                  );
                }),
                // const SizedBox(height: 24),
                // const Text(
                //   'Notifications',
                //   style: TextStyle(
                //     fontSize: 16,
                //     fontWeight: FontWeight.bold,
                //     color: Colors.grey,
                //   ),
                // ),
                // const SizedBox(height: 16),
                // SwitchListTile(
                //   title: const Text('Push Notifications'),
                //   subtitle: const Text('Receive travel offers and updates'),
                //   value: true,
                //   onChanged: (value) {},
                // ),
                // SwitchListTile(
                //   title: const Text('Email Notifications'),
                //   subtitle: const Text('Receive updates via email'),
                //   value: true,
                //   onChanged: (value) {},
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
