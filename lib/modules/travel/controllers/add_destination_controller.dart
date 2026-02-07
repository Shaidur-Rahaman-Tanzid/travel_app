import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Add Destination Controller - Manages form state and Firebase operations
/// Handles adding new travel destinations to Firestore
class AddDestinationController extends GetxController {
  // Form Key
  final formKey = GlobalKey<FormState>();

  // Text controllers
  final nameController = TextEditingController();
  final countryController = TextEditingController();
  final descriptionController = TextEditingController();
  final longDescriptionController = TextEditingController();
  final imageUrlController = TextEditingController();
  final durationController = TextEditingController();
  final bestTimeToVisitController = TextEditingController();
  final attractionsController = TextEditingController();
  final estimateBudgetController = TextEditingController();

  // Reactive variables
  final RxString selectedCategory = ''.obs;
  final RxString selectedBudget = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString successMessage = ''.obs;
  final RxString imageUrlPreview = ''.obs; // For live preview updates
  final RxList<String> imageUrls = <String>[].obs; // Multiple image URLs

  // Static category and budget options
  final List<String> categories = [
    'Beach',
    'Mountain',
    'City',
    'Historical',
    'Adventure',
    'Nature',
    'Cultural',
    'Religious',
  ];

  final List<String> budgets = [
    'Low',
    'Medium',
    'High',
  ];

  // Firebase Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    // Initialize with default category and budget
    selectedCategory.value = categories.first;
    selectedBudget.value = budgets.first;
    
    // Listen to image URL changes for live preview
    imageUrlController.addListener(() {
      imageUrlPreview.value = imageUrlController.text;
    });
  }

  /// Add image URL to the list
  void addImageUrl(String url) {
    if (url.trim().isNotEmpty && !imageUrls.contains(url.trim())) {
      imageUrls.add(url.trim());
      imageUrlController.clear();
      imageUrlPreview.value = '';
    }
  }

  /// Remove image URL from the list
  void removeImageUrl(String url) {
    imageUrls.remove(url);
  }

  /// Add destination to Firebase
  Future<void> addDestination() async {
    // Clear previous messages
    errorMessage.value = '';
    successMessage.value = '';

    // Validate form
    if (!formKey.currentState!.validate()) {
      errorMessage.value = 'Please fill all required fields correctly';
      return;
    }

    // Check if at least one image URL is provided
    if (imageUrls.isEmpty) {
      errorMessage.value = 'Please add at least one image URL';
      return;
    }

    try {
      isLoading.value = true;

      // Parse attractions (comma-separated string to list)
      final attractions = attractionsController.text
          .split(',')
          .map((a) => a.trim())
          .where((a) => a.isNotEmpty)
          .toList();

      // Generate a unique ID for the destination
      final docRef = _firestore.collection('destinations').doc();
      final destinationId = docRef.id;

      // Create destination object
      final destination = {
        'id': destinationId,
        'name': nameController.text.trim(),
        'country': countryController.text.trim(),
        'description': descriptionController.text.trim(),
        'longDescription': longDescriptionController.text.trim(),
        'imageUrl': imageUrls.first, // Use first image as primary
        'imageUrls': imageUrls.toList(), // Store all images
        'category': selectedCategory.value,
        'budget': selectedBudget.value,
        'duration': durationController.text.trim(),
        'bestTimeToVisit': bestTimeToVisitController.text.trim(),
        'estimateBudget': estimateBudgetController.text.trim(),
        'attractions': attractions,
        'image': '', // Keep for backward compatibility
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'createdBy': 'admin', // Track which admin added this
      };

      // Save to Firestore
      await docRef.set(destination);

      // Show success message
      successMessage.value =
          '✓ Destination "${nameController.text}" added successfully!';

      // Clear form after successful submission
      _clearForm();

      // Navigate back after 2 seconds
      await Future.delayed(const Duration(seconds: 2));
      Get.back();
    } on FirebaseException catch (e) {
      errorMessage.value = 'Firebase Error: ${e.message}';
      print('Firebase Error: $e');
    } catch (e) {
      errorMessage.value = 'Error adding destination: ${e.toString()}';
      print('Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Clear all form fields
  void _clearForm() {
    nameController.clear();
    countryController.clear();
    descriptionController.clear();
    longDescriptionController.clear();
    imageUrlController.clear();
    durationController.clear();
    bestTimeToVisitController.clear();
    attractionsController.clear();
    estimateBudgetController.clear();
    imageUrls.clear();
    selectedCategory.value = categories.first;
    selectedBudget.value = budgets.first;
  }

  @override
  void onClose() {
    // Dispose text controllers
    nameController.dispose();
    countryController.dispose();
    descriptionController.dispose();
    longDescriptionController.dispose();
    imageUrlController.dispose();
    durationController.dispose();
    bestTimeToVisitController.dispose();
    attractionsController.dispose();
    estimateBudgetController.dispose();
    super.onClose();
  }
}
