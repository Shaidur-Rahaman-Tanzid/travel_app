import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_app/data/models/travel_model.dart';

/// Edit Destination Controller - Manages form state and Firebase operations for editing
/// Handles updating and deleting travel destinations in Firestore
class EditDestinationController extends GetxController {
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
  final ratingController = TextEditingController();
  final reviewsController = TextEditingController();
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

  // Current destination being edited
  late TravelModel currentDestination;
  late String firestoreDocId;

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
    // Get the destination to edit from arguments
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      currentDestination = args['destination'] as TravelModel;
      firestoreDocId = args['docId'] as String;
      _loadDestinationData();
    }
    
    // Listen to image URL changes for live preview
    imageUrlController.addListener(() {
      imageUrlPreview.value = imageUrlController.text;
    });
  }

  /// Load destination data into form fields
  void _loadDestinationData() {
    nameController.text = currentDestination.name;
    countryController.text = currentDestination.country;
    descriptionController.text = currentDestination.description;
    longDescriptionController.text = currentDestination.longDescription;
    imageUrlController.text = currentDestination.imageUrl ?? '';
    imageUrlPreview.value = currentDestination.imageUrl ?? ''; // Initialize preview
    imageUrls.value = List.from(currentDestination.imageUrls); // Load existing image URLs
    durationController.text = currentDestination.duration;
    bestTimeToVisitController.text = currentDestination.bestTimeToVisit;
    estimateBudgetController.text = currentDestination.estimateBudget ?? '';
    attractionsController.text = currentDestination.attractions.join(', ');
    selectedCategory.value = currentDestination.category;
    selectedBudget.value = currentDestination.budget;
  }

  /// Update destination in Firebase
  Future<void> updateDestination() async {
    // Clear previous messages
    errorMessage.value = '';
    successMessage.value = '';

    // Validate form
    if (!formKey.currentState!.validate()) {
      errorMessage.value = 'Please fill all required fields correctly';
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

      // Update destination object
      final updatedData = {
        'name': nameController.text.trim(),
        'country': countryController.text.trim(),
        'description': descriptionController.text.trim(),
        'longDescription': longDescriptionController.text.trim(),
        'imageUrl': imageUrlController.text.trim(),
        'imageUrls': imageUrls, // Add multiple image URLs
        'category': selectedCategory.value,
        'budget': selectedBudget.value,
        'duration': durationController.text.trim(),
        'bestTimeToVisit': bestTimeToVisitController.text.trim(),
        'estimateBudget': estimateBudgetController.text.trim(),
        'attractions': attractions,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Update in Firestore
      await _firestore
          .collection('destinations')
          .doc(firestoreDocId)
          .update(updatedData);

      // Show success message
      successMessage.value = '✓ Destination updated successfully!';

      // Navigate back after 1.5 seconds
      await Future.delayed(const Duration(milliseconds: 1500));
      Get.back();
    } on FirebaseException catch (e) {
      errorMessage.value = 'Firebase Error: ${e.message}';
      print('Firebase Error: $e');
    } catch (e) {
      errorMessage.value = 'Error updating destination: ${e.toString()}';
      print('Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Show delete confirmation dialog
  void showDeleteDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Destination'),
        content: Text(
          'Are you sure you want to delete "${currentDestination.name}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              deleteDestination();
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// Delete destination from Firebase
  Future<void> deleteDestination() async {
    try {
      isLoading.value = true;

      // Delete from Firestore
      await _firestore
          .collection('destinations')
          .doc(firestoreDocId)
          .delete();

      // Show success message
      successMessage.value =
          '✓ Destination "${currentDestination.name}" deleted successfully!';

      // Navigate back after 1.5 seconds
      await Future.delayed(const Duration(milliseconds: 1500));
      Get.back();
    } on FirebaseException catch (e) {
      errorMessage.value = 'Firebase Error: ${e.message}';
      print('Firebase Error: $e');
    } catch (e) {
      errorMessage.value = 'Error deleting destination: ${e.toString()}';
      print('Error: $e');
    } finally {
      isLoading.value = false;
    }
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
    ratingController.dispose();
    reviewsController.dispose();
    attractionsController.dispose();
    estimateBudgetController.dispose();
    super.onClose();
  }

  /// Add a new image URL to the list
  void addImageUrl(String url) {
    if (url.isNotEmpty && url.startsWith('http')) {
      imageUrls.add(url);
    }
  }

  /// Remove an image URL from the list
  void removeImageUrl(int index) {
    if (index >= 0 && index < imageUrls.length) {
      imageUrls.removeAt(index);
    }
  }

  /// Move image URL up in the list
  void moveImageUrlUp(int index) {
    if (index > 0 && index < imageUrls.length) {
      final temp = imageUrls[index];
      imageUrls[index] = imageUrls[index - 1];
      imageUrls[index - 1] = temp;
      imageUrls.refresh();
    }
  }

  /// Move image URL down in the list
  void moveImageUrlDown(int index) {
    if (index >= 0 && index < imageUrls.length - 1) {
      final temp = imageUrls[index];
      imageUrls[index] = imageUrls[index + 1];
      imageUrls[index + 1] = temp;
      imageUrls.refresh();
    }
  }
}
