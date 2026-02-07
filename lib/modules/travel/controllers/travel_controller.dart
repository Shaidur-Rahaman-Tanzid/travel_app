import 'dart:async';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_app/data/models/travel_model.dart';

/// Travel Controller - Manages all travel-related state and logic
/// This controller uses GetX for reactive state management and follows SOLID principles.
class TravelController extends GetxController {
  // Reactive variables for display
  final RxList<TravelModel> travels = <TravelModel>[].obs;
  final RxList<TravelModel> filteredTravels = <TravelModel>[].obs;
  
  // Loading and error states
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt selectedIndex = (-1).obs;

  // Search and filter states
  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = 'All'.obs;
  final RxString selectedBudget = 'All'.obs;
  final RxString sortBy = 'Popularity'.obs;

  // Firebase Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Map to store Firestore document IDs for admin operations
  final Map<String, String> firestoreDocIds = {};
  
  // Stream subscription for real-time updates
  StreamSubscription? _firestoreSubscription;

  /// Initialize controller - called when controller is bound to a route
  @override
  void onInit() {
    super.onInit();
    setupRealtimeListener();
  }

  /// Setup real-time listener for Firestore destinations
  void setupRealtimeListener() {
    _firestoreSubscription = _firestore
        .collection('destinations')
        .snapshots()
        .listen(
          (snapshot) {
            _updateDestinationsFromSnapshot(snapshot);
          },
          onError: (error) {
            print('Firestore listener error: $error');
            // Fallback to manual load
            loadTravelDestinations();
          },
        );
  }

  /// Update destinations from Firestore snapshot
  void _updateDestinationsFromSnapshot(QuerySnapshot snapshot) {
    try {
      final firebaseList = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        // Store the Firestore document ID for admin operations
        final destinationName = data['name'] as String? ?? '';
        firestoreDocIds[destinationName] = doc.id;
        
        return TravelModel(
          id: doc.id, // Use Firestore document ID
          name: destinationName,
          country: data['country'] as String? ?? '',
          description: data['description'] as String? ?? '',
          longDescription: data['longDescription'] as String? ?? '',
          image: data['image'] as String? ?? '',
          imageUrl: data['imageUrl'] as String?,
          imageUrls: List<String>.from(data['imageUrls'] as List? ?? []),
          rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
          reviews: data['reviews'] as int? ?? 0,
          bestTimeToVisit: data['bestTimeToVisit'] as String? ?? '',
          attractions: List<String>.from(data['attractions'] as List? ?? []),
          duration: data['duration'] as String? ?? '',
          category: data['category'] as String? ?? 'City',
          budget: data['budget'] as String? ?? 'Medium',
          estimateBudget: data['estimateBudget'] as String?,
        );
      }).toList();

      // Use only Firebase data
      travels.value = firebaseList;
      isLoading.value = false;
      errorMessage.value = '';
      
      // Initialize filtered list
      applyFilters();
    } catch (e) {
      print('Error updating destinations: $e');
      errorMessage.value = 'Error updating destinations: ${e.toString()}';
    }
  }

  /// Load all travel destinations from Firebase and local data
  /// Firebase data takes precedence, local data is used as fallback
  Future<void> loadTravelDestinations() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Try to load from Firebase first
      try {
        final snapshot =
            await _firestore.collection('destinations').get();
        final firebaseList = snapshot.docs.map((doc) {
          final data = doc.data();
          // Store the Firestore document ID for admin operations
          final destinationName = data['name'] as String? ?? '';
          firestoreDocIds[destinationName] = doc.id;
          
          return TravelModel(
            id: doc.id, // Use Firestore document ID
            name: destinationName,
            country: data['country'] as String? ?? '',
            description: data['description'] as String? ?? '',
            longDescription: data['longDescription'] as String? ?? '',
            image: data['image'] as String? ?? '',
            imageUrl: data['imageUrl'] as String?,
            imageUrls: List<String>.from(data['imageUrls'] as List? ?? []),
            rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
            reviews: data['reviews'] as int? ?? 0,
            bestTimeToVisit: data['bestTimeToVisit'] as String? ?? '',
            attractions: List<String>.from(data['attractions'] as List? ?? []),
            duration: data['duration'] as String? ?? '',
            category: data['category'] as String? ?? 'City',
            budget: data['budget'] as String? ?? 'Medium',
            estimateBudget: data['estimateBudget'] as String?,
          );
        }).toList();

        // Use only Firebase data
        travels.value = firebaseList;
      } catch (firebaseError) {
        // Firebase is required, show error
        print('Firebase loading failed: $firebaseError');
        errorMessage.value = 'Failed to load destinations from Firebase. Please check your internet connection.';
        travels.value = [];
      }

      // Initialize filtered list
      applyFilters();
    } catch (e) {
      errorMessage.value = 'Error loading travel destinations: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  /// Apply all filters and sorting
  void applyFilters() {
    List<TravelModel> result = List.from(travels);

    // Apply search filter
    if (searchQuery.value.isNotEmpty) {
      result = result
          .where((travel) =>
              travel.name
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              travel.country
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()))
          .toList();
    }

    // Apply category filter
    if (selectedCategory.value != 'All') {
      result = result
          .where((travel) =>
              travel.category.toLowerCase() ==
              selectedCategory.value.toLowerCase())
          .toList();
    }

    // Apply budget filter
    if (selectedBudget.value != 'All') {
      result = result
          .where((travel) =>
              travel.budget.toLowerCase() ==
              selectedBudget.value.toLowerCase())
          .toList();
    }

    // Apply sorting
    switch (sortBy.value) {
      case 'Rating':
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'Alphabetical':
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'Popularity':
      default:
        result.sort((a, b) => b.reviews.compareTo(a.reviews));
        break;
    }

    filteredTravels.value = result;
  }

  /// Update search query and apply filters
  void updateSearchQuery(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  /// Update category filter
  void updateCategory(String category) {
    selectedCategory.value = category;
    applyFilters();
  }

  /// Update budget filter
  void updateBudget(String budget) {
    selectedBudget.value = budget;
    applyFilters();
  }

  /// Update sort option
  void updateSortBy(String sort) {
    sortBy.value = sort;
    applyFilters();
  }
  /// Get a travel destination by ID
  TravelModel? getTravelById(String id) {
    try {
      return travels.firstWhere((travel) => travel.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get filtered travel destinations by country
  RxList<TravelModel> getTravelsByCountry(String country) {
    final filtered = travels
        .where((travel) =>
            travel.country.toLowerCase().contains(country.toLowerCase()))
        .toList();
    return filtered.obs;
  }

  /// Get top rated travel destinations
  List<TravelModel> getTopRatedTravels({int limit = 5}) {
    final sorted = List<TravelModel>.from(travels)
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(limit).toList();
  }

  /// Get available categories
  List<String> getCategories() {
    return [
      'All',
      'Beach',
      'Mountain',
      'City',
      'Historical',
      'Adventure',
      'Nature',
      'Cultural',
      'Religious',
    ];
  }

  /// Get available budgets
  List<String> getBudgets() {
    return [
      'All',
      'Low',
      'Medium',
      'High',
    ];
  }

  /// Select a travel destination
  void selectTravel(int index) {
    selectedIndex.value = index;
  }

  /// Clear selected travel
  void clearSelection() {
    selectedIndex.value = -1;
  }

  /// Get Firestore document ID for a destination (for admin operations)
  String? getFirestoreDocId(String destinationName) {
    return firestoreDocIds[destinationName];
  }

  /// Delete a destination from Firestore (admin only)
  Future<void> deleteDestination(String docId) async {
    try {
      isLoading.value = true;
      await _firestore.collection('destinations').doc(docId).delete();
      
      // Remove from local lists
      travels.removeWhere((travel) => travel.id == docId);
      filteredTravels.removeWhere((travel) => travel.id == docId);
      
      // Remove from firestoreDocIds map
      firestoreDocIds.removeWhere((key, value) => value == docId);
      
      isLoading.value = false;
      errorMessage.value = '';
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Error deleting destination: ${e.toString()}';
      print('Error deleting destination: $e');
      rethrow;
    }
  }

  /// Refresh travel data
  Future<void> refresh() async {
    await loadTravelDestinations();
  }

  /// Dispose controller resources
  @override
  void onClose() {
    _firestoreSubscription?.cancel();
    travels.clear();
    filteredTravels.clear();
    super.onClose();
  }
}
