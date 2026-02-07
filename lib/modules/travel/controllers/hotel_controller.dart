import 'dart:async';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_app/data/models/hotel_model.dart';

/// Hotel Controller - Manages all hotel-related state and logic
class HotelController extends GetxController {
  // Reactive variables for display
  final RxList<HotelModel> hotels = <HotelModel>[].obs;
  final RxList<HotelModel> filteredHotels = <HotelModel>[].obs;
  
  // Loading and error states
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt selectedIndex = (-1).obs;

  // Search and filter states
  final RxString searchQuery = ''.obs;
  final RxString selectedPriceRange = 'All'.obs;
  final RxString sortBy = 'Popularity'.obs;

  // Firebase Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Map to store Firestore document IDs for admin operations
  final Map<String, String> firestoreDocIds = {};
  
  // Stream subscription for real-time updates
  StreamSubscription? _firestoreSubscription;

  /// Initialize controller
  @override
  void onInit() {
    super.onInit();
    setupRealtimeListener();
  }

  /// Setup real-time listener for Firestore hotels
  void setupRealtimeListener() {
    _firestoreSubscription = _firestore
        .collection('hotels')
        .snapshots()
        .listen(
          (snapshot) {
            _updateHotelsFromSnapshot(snapshot);
          },
          onError: (error) {
            print('Firestore listener error: $error');
            // Don't show error for permission denied on initial load
            // Just try to load empty list or cached data
            errorMessage.value = '';
            isLoading.value = false;
            hotels.value = [];
            filteredHotels.value = [];
          },
        );
  }

  /// Update hotels from Firestore snapshot
  void _updateHotelsFromSnapshot(QuerySnapshot snapshot) {
    try {
      final firebaseList = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        final hotelName = data['name'] as String? ?? '';
        firestoreDocIds[hotelName] = doc.id;
        
        return HotelModel(
          id: doc.id,
          name: hotelName,
          location: data['location'] as String? ?? '',
          description: data['description'] as String? ?? '',
          longDescription: data['longDescription'] as String? ?? '',
          image: data['image'] as String? ?? '',
          rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
          reviews: data['reviews'] as int? ?? 0,
          amenities: List<String>.from(data['amenities'] as List? ?? []),
          priceRange: data['priceRange'] as String? ?? 'Mid-range',
          imageUrl: data['imageUrl'] as String?,
          imageUrls: List<String>.from(data['imageUrls'] as List? ?? []),
          minPrice: data['minPrice'] as String? ?? '0',
          maxPrice: data['maxPrice'] as String? ?? '0',
          currency: data['currency'] as String? ?? 'USD',
        );
      }).toList();

      hotels.value = firebaseList;
      isLoading.value = false;
      errorMessage.value = '';
      
      // Apply filters
      applyFilters();
    } catch (e) {
      print('Error updating hotels: $e');
      errorMessage.value = 'Error updating hotels: ${e.toString()}';
    }
  }

  /// Load all hotels from Firebase
  Future<void> loadHotels() async {
    try {
      isLoading.value = true;
      final querySnapshot =
          await _firestore.collection('hotels').get();
      
      final firebaseList = querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        final hotelName = data['name'] as String? ?? '';
        firestoreDocIds[hotelName] = doc.id;
        
        return HotelModel.fromJson({...data, 'id': doc.id});
      }).toList();

      hotels.value = firebaseList;
      isLoading.value = false;
      errorMessage.value = '';
      
      applyFilters();
    } catch (e) {
      isLoading.value = false;
      // Silently handle permission errors
      if (e.toString().contains('permission-denied') || e.toString().contains('PERMISSION_DENIED')) {
        errorMessage.value = '';
        hotels.value = [];
        filteredHotels.value = [];
      } else {
        errorMessage.value = 'Error loading hotels: ${e.toString()}';
      }
      print('Error loading hotels: $e');
    }
  }

  /// Search hotels by query
  void searchHotels(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  /// Filter hotels by price range
  void filterByPriceRange(String priceRange) {
    selectedPriceRange.value = priceRange;
    applyFilters();
  }

  /// Apply all filters and search
  void applyFilters() {
    try {
      List<HotelModel> filtered = hotels;

      // Apply search filter
      if (searchQuery.value.isNotEmpty) {
        filtered = filtered
            .where((hotel) =>
                hotel.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
                hotel.location.toLowerCase().contains(searchQuery.value.toLowerCase()))
            .toList();
      }

      // Apply price range filter
      if (selectedPriceRange.value != 'All') {
        filtered = filtered
            .where((hotel) => hotel.priceRange == selectedPriceRange.value)
            .toList();
      }

      // Apply sorting
      if (sortBy.value == 'Price: Low to High') {
        filtered.sort((a, b) => int.parse(a.minPrice).compareTo(int.parse(b.minPrice)));
      } else if (sortBy.value == 'Price: High to Low') {
        filtered.sort((a, b) => int.parse(b.maxPrice).compareTo(int.parse(a.maxPrice)));
      } else if (sortBy.value == 'Rating') {
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
      }

      filteredHotels.value = filtered;
    } catch (e) {
      print('Error applying filters: $e');
    }
  }

  /// Get hotel by ID
  HotelModel? getHotelById(String id) {
    try {
      return hotels.firstWhere((hotel) => hotel.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get available price ranges
  List<String> getPriceRanges() {
    return [
      'All',
      'Budget',
      'Mid-range',
      'Luxury',
    ];
  }

  /// Select a hotel
  void selectHotel(int index) {
    selectedIndex.value = index;
  }

  /// Clear selected hotel
  void clearSelection() {
    selectedIndex.value = -1;
  }

  /// Get Firestore document ID for a hotel (for admin operations)
  String? getFirestoreDocId(String hotelName) {
    return firestoreDocIds[hotelName];
  }

  /// Add a new hotel (admin only)
  Future<void> addHotel(HotelModel hotel) async {
    try {
      isLoading.value = true;
      
      // Generate a unique ID for the hotel
      final docRef = _firestore.collection('hotels').doc();
      final hotelId = docRef.id;

      // Create hotel object with all fields
      final hotelData = {
        'id': hotelId,
        'name': hotel.name,
        'location': hotel.location,
        'description': hotel.description,
        'longDescription': hotel.longDescription,
        'imageUrl': hotel.imageUrls.isNotEmpty ? hotel.imageUrls.first : hotel.image,
        'imageUrls': hotel.imageUrls,
        'image': hotel.image,
        'rating': hotel.rating,
        'reviews': hotel.reviews,
        'amenities': hotel.amenities,
        'priceRange': hotel.priceRange,
        'minPrice': hotel.minPrice,
        'maxPrice': hotel.maxPrice,
        'currency': hotel.currency,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'createdBy': 'admin',
      };

      // Save to Firestore
      await docRef.set(hotelData);
      
      firestoreDocIds[hotel.name] = hotelId;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Error adding hotel: ${e.toString()}';
      print('Error adding hotel: $e');
      rethrow;
    }
  }

  /// Update a hotel (admin only)
  Future<void> updateHotel(String docId, HotelModel hotel) async {
    try {
      isLoading.value = true;
      
      // Create hotel object with all fields
      final hotelData = {
        'name': hotel.name,
        'location': hotel.location,
        'description': hotel.description,
        'longDescription': hotel.longDescription,
        'imageUrl': hotel.imageUrls.isNotEmpty ? hotel.imageUrls.first : hotel.image,
        'imageUrls': hotel.imageUrls,
        'image': hotel.image,
        'rating': hotel.rating,
        'reviews': hotel.reviews,
        'amenities': hotel.amenities,
        'priceRange': hotel.priceRange,
        'minPrice': hotel.minPrice,
        'maxPrice': hotel.maxPrice,
        'currency': hotel.currency,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('hotels').doc(docId).update(hotelData);
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Error updating hotel: ${e.toString()}';
      print('Error updating hotel: $e');
      rethrow;
    }
  }

  /// Delete a hotel (admin only)
  Future<void> deleteHotel(String docId) async {
    try {
      isLoading.value = true;
      await _firestore.collection('hotels').doc(docId).delete();
      
      // Remove from local lists
      hotels.removeWhere((hotel) => hotel.id == docId);
      filteredHotels.removeWhere((hotel) => hotel.id == docId);
      
      // Remove from firestoreDocIds map
      firestoreDocIds.removeWhere((key, value) => value == docId);
      
      isLoading.value = false;
      errorMessage.value = '';
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Error deleting hotel: ${e.toString()}';
      print('Error deleting hotel: $e');
      rethrow;
    }
  }

  /// Refresh hotel data
  Future<void> refresh() async {
    await loadHotels();
  }

  /// Dispose controller resources
  @override
  void onClose() {
    _firestoreSubscription?.cancel();
    hotels.clear();
    filteredHotels.clear();
    super.onClose();
  }
}
