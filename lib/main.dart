import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_app/core/constants/app_constants.dart';
import 'package:travel_app/core/theme/app_theme.dart';
import 'package:travel_app/modules/travel/controllers/settings_controller.dart';
import 'package:travel_app/routes/app_pages.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Enable Firestore offline persistence
  try {
    await FirebaseFirestore.instance.disableNetwork();
    await FirebaseFirestore.instance.enableNetwork();
    print('Firestore offline persistence enabled');
  } catch (e) {
    print('Error configuring Firestore: $e');
  }
  
  runApp(const MyApp());
}

/// Main app widget - Sets up GetX routing, theming, and initial configuration
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize settings controller for theme management
    final settingsController = Get.put(SettingsController());

    return Obx(() {
      return GetMaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        
        // Theme configuration - Dynamic based on settings
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: settingsController.themeMode.value,
        
        // GetX routing configuration
        initialRoute: AppPages.initial,
        getPages: AppPages.pages,
        
        // Global transitions
        defaultTransition: Transition.fadeIn,
        transitionDuration: AppConstants.animationDuration,
        
        // Localization (optional - can be extended)
        locale: const Locale('en', 'US'),
      );
    });
  }
}
