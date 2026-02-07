import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_app/modules/travel/controllers/travel_controller.dart';

/// Settings Controller - Manages app-wide settings including theme, budget preferences, and tour planning
class SettingsController extends GetxController {
  // Theme settings
  final themeMode = ThemeMode.system.obs;

  // Budget settings
  final selectedBudgetFilter = 'All'.obs;
  final maxBudgetPerDay = 100.0.obs;

  // Tour planning
  final tourPlanDestinations = <String>[].obs; // IDs of selected destinations
  final totalDays = 0.obs;
  final totalBudget = 0.0.obs;

  // User preferences
  final favoritedOnly = false.obs;
  final showOnlyBeginnerFriendly = false.obs;

  static const String _tourPlanKey = 'tour_plan_destinations';
  static const String _themeModeKey = 'theme_mode';
  static const String _maxBudgetKey = 'max_budget_per_day';

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  /// Load all settings from SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load tour plan
      final savedTourPlan = prefs.getStringList(_tourPlanKey) ?? [];
      tourPlanDestinations.value = savedTourPlan;
      
      // Load theme mode
      final themeModeIndex = prefs.getInt(_themeModeKey) ?? ThemeMode.system.index;
      themeMode.value = ThemeMode.values[themeModeIndex];
      
      // Load max budget
      final budget = prefs.getDouble(_maxBudgetKey) ?? 100.0;
      maxBudgetPerDay.value = budget;
      
      _updateTourStats();
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  /// Save tour plan to SharedPreferences
  Future<void> _saveTourPlan() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_tourPlanKey, tourPlanDestinations);
    } catch (e) {
      print('Error saving tour plan: $e');
    }
  }

  /// Save theme mode to SharedPreferences
  Future<void> _saveThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeModeKey, themeMode.value.index);
    } catch (e) {
      print('Error saving theme mode: $e');
    }
  }

  /// Save max budget to SharedPreferences
  Future<void> _saveMaxBudget() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_maxBudgetKey, maxBudgetPerDay.value);
    } catch (e) {
      print('Error saving max budget: $e');
    }
  }

  /// Change theme mode
  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    _saveThemeMode();
    Get.changeThemeMode(mode);
  }

  /// Toggle between light and dark theme
  void toggleTheme() {
    final newMode = themeMode.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    setThemeMode(newMode);
  }

  /// Set max budget per day
  void setMaxBudgetPerDay(double budget) {
    maxBudgetPerDay.value = budget;
    _saveMaxBudget();
    _updateTourStats();
  }

  /// Add destination to tour plan
  void addToTourPlan(String travelId) {
    if (!tourPlanDestinations.contains(travelId)) {
      tourPlanDestinations.add(travelId);
      _saveTourPlan();
      _updateTourStats();
    }
  }

  /// Remove destination from tour plan
  void removeFromTourPlan(String travelId) {
    tourPlanDestinations.removeWhere((id) => id == travelId);
    _saveTourPlan();
    _updateTourStats();
  }

  /// Check if destination is in tour plan
  bool isInTourPlan(String travelId) {
    return tourPlanDestinations.contains(travelId);
  }

  /// Clear all tour plans
  void clearTourPlan() {
    tourPlanDestinations.clear();
    _saveTourPlan();
    _updateTourStats();
  }

  /// Update tour statistics (total days and budget)
  void _updateTourStats() {
    try {
      final travelController = Get.find<TravelController>();
      
      // Calculate total days and budget based on actual destinations
      int totalDaysCount = 0;
      double totalBudgetAmount = 0.0;
      
      for (String destinationId in tourPlanDestinations) {
        final travel = travelController.getTravelById(destinationId);
        if (travel != null) {
          // Parse duration (e.g., "3 days" -> 3)
          final durationMatch = RegExp(r'(\d+)').firstMatch(travel.duration);
          if (durationMatch != null) {
            totalDaysCount += int.parse(durationMatch.group(1)!);
          }
          
          // Parse estimateBudget (e.g., "$500-$1000" -> average 750)
          if (travel.estimateBudget != null && travel.estimateBudget!.isNotEmpty) {
            final budgetMatch = RegExp(r'(\d+)').allMatches(travel.estimateBudget!);
            final matches = budgetMatch.toList();
            if (matches.isNotEmpty) {
              final first = double.parse(matches.first.group(1)!);
              final last = matches.length > 1 ? double.parse(matches.last.group(1)!) : first;
              totalBudgetAmount += (first + last) / 2; // Average of range
            }
          }
        }
      }
      
      totalDays.value = totalDaysCount;
      totalBudget.value = totalBudgetAmount;
    } catch (e) {
      // Fallback to default calculation if TravelController not available
      totalDays.value = tourPlanDestinations.length * 2;
      totalBudget.value = tourPlanDestinations.length * (maxBudgetPerDay.value * 2);
    }
  }

  /// Set budget filter
  void setBudgetFilter(String budget) {
    selectedBudgetFilter.value = budget;
  }

  /// Toggle show only favorited
  void toggleFavoritedOnly() {
    favoritedOnly.toggle();
  }

  /// Toggle beginner friendly filter
  void toggleBeginnerFriendly() {
    showOnlyBeginnerFriendly.toggle();
  }

  /// Get theme mode name
  String getThemeModeName() {
    switch (themeMode.value) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }
}
