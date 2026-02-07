import 'dart:async';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_app/data/models/transportation_model.dart';

/// Transportation Controller - Manages all transportation-related state and logic
class TransportationController extends GetxController {
  // Reactive variables for display
  final RxList<TransportationModel> transportations = <TransportationModel>[].obs;
  final RxList<TransportationModel> filteredTransportations = <TransportationModel>[].obs;
  
  // Loading and error states
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt selectedIndex = (-1).obs;

  // Search and filter states
  final RxString searchQuery = ''.obs;
  final RxString selectedType = 'All'.obs;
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

  /// Setup real-time listener for Firestore transportations
  void setupRealtimeListener() {
    _firestoreSubscription = _firestore
        .collection('transportations')
        .snapshots()
        .listen(
          (snapshot) {
            _updateTransportationsFromSnapshot(snapshot);
          },
          onError: (error) {
            print('Firestore listener error: $error');
            errorMessage.value = '';
            isLoading.value = false;
            transportations.value = [];
            filteredTransportations.value = [];
          },
        );
  }

  /// Update transportations from Firestore snapshot
  void _updateTransportationsFromSnapshot(QuerySnapshot snapshot) {
    try {
      final firebaseList = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        final transportName = data['name'] as String? ?? '';
        firestoreDocIds[transportName] = doc.id;
        
        return TransportationModel(
          id: doc.id,
          name: transportName,
          type: data['type'] as String? ?? 'Bus',
          departureLocation: data['departureLocation'] as String? ?? '',
          arrivalLocation: data['arrivalLocation'] as String? ?? '',
          description: data['description'] as String? ?? '',
          longDescription: data['longDescription'] as String? ?? '',
          image: data['image'] as String? ?? '',
          rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
          reviews: data['reviews'] as int? ?? 0,
          amenities: List<String>.from(data['amenities'] as List? ?? []),
          duration: data['duration'] as String? ?? '',
          imageUrl: data['imageUrl'] as String?,
          imageUrls: List<String>.from(data['imageUrls'] as List? ?? []),
          minPrice: data['minPrice'] as String? ?? '0',
          maxPrice: data['maxPrice'] as String? ?? '0',
          currency: data['currency'] as String? ?? 'USD',
        );
      }).toList();

      transportations.value = firebaseList;
      isLoading.value = false;
      errorMessage.value = '';
      
      // Apply filters
      applyFilters();
    } catch (e) {
      print('Error updating transportations: $e');
      errorMessage.value = 'Error updating transportations: ${e.toString()}';
    }
  }

  /// Load all transportations from Firebase
  Future<void> loadTransportations() async {
    try {
      isLoading.value = true;
      final querySnapshot =
          await _firestore.collection('transportations').get();
      
      final firebaseList = querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        final transportName = data['name'] as String? ?? '';
        firestoreDocIds[transportName] = doc.id;
        
        return TransportationModel.fromJson({...data, 'id': doc.id});
      }).toList();

      transportations.value = firebaseList;
      isLoading.value = false;
      errorMessage.value = '';
      
      applyFilters();
    } catch (e) {
      isLoading.value = false;
      if (e.toString().contains('permission-denied') || e.toString().contains('PERMISSION_DENIED')) {
        errorMessage.value = '';
        transportations.value = [];
        filteredTransportations.value = [];
      } else {
        errorMessage.value = 'Error loading transportations: ${e.toString()}';
      }
      print('Error loading transportations: $e');
    }
  }

  /// Search transportations by query
  void searchTransportations(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  /// Filter transportations by type
  void filterByType(String type) {
    selectedType.value = type;
    applyFilters();
  }

  /// Apply all filters and search
  void applyFilters() {
    try {
      List<TransportationModel> filtered = transportations;

      // Apply search filter
      if (searchQuery.value.isNotEmpty) {
        filtered = filtered
            .where((transport) =>
                transport.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
                transport.departureLocation.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
                transport.arrivalLocation.toLowerCase().contains(searchQuery.value.toLowerCase()))
            .toList();
      }

      // Apply type filter
      if (selectedType.value != 'All') {
        filtered = filtered
            .where((transport) => transport.type == selectedType.value)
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

      filteredTransportations.value = filtered;
    } catch (e) {
      print('Error applying filters: $e');
    }
  }

  /// Get transportation by ID
  TransportationModel? getTransportationById(String id) {
    try {
      return transportations.firstWhere((transport) => transport.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get available transportation types
  List<String> getTransportationTypes() {
    return [
      'All',
      'Train',
      'Bus',
      'Ship',
      'Air',
    ];
  }

  /// Select a transportation
  void selectTransportation(int index) {
    selectedIndex.value = index;
  }

  /// Clear selected transportation
  void clearSelection() {
    selectedIndex.value = -1;
  }

  /// Get Firestore document ID for a transportation (for admin operations)
  String? getFirestoreDocId(String transportName) {
    return firestoreDocIds[transportName];
  }

  /// Add a new transportation (admin only)
  Future<void> addTransportation(TransportationModel transportation) async {
    try {
      isLoading.value = true;
      
      // Generate a unique ID for the transportation
      final docRef = _firestore.collection('transportations').doc();
      final transportId = docRef.id;

      // Create transportation object with all fields
      final transportData = {
        'id': transportId,
        'name': transportation.name,
        'type': transportation.type,
        'departureLocation': transportation.departureLocation,
        'arrivalLocation': transportation.arrivalLocation,
        'description': transportation.description,
        'longDescription': transportation.longDescription,
        'imageUrl': transportation.imageUrls.isNotEmpty ? transportation.imageUrls.first : transportation.image,
        'imageUrls': transportation.imageUrls,
        'image': transportation.image,
        'rating': transportation.rating,
        'reviews': transportation.reviews,
        'amenities': transportation.amenities,
        'duration': transportation.duration,
        'minPrice': transportation.minPrice,
        'maxPrice': transportation.maxPrice,
        'currency': transportation.currency,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'createdBy': 'admin',
      };

      // Save to Firestore
      await docRef.set(transportData);
      
      firestoreDocIds[transportation.name] = transportId;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Error adding transportation: ${e.toString()}';
      print('Error adding transportation: $e');
      rethrow;
    }
  }

  /// Update a transportation (admin only)
  Future<void> updateTransportation(String docId, TransportationModel transportation) async {
    try {
      isLoading.value = true;
      
      // Create transportation object with all fields
      final transportData = {
        'name': transportation.name,
        'type': transportation.type,
        'departureLocation': transportation.departureLocation,
        'arrivalLocation': transportation.arrivalLocation,
        'description': transportation.description,
        'longDescription': transportation.longDescription,
        'imageUrl': transportation.imageUrls.isNotEmpty ? transportation.imageUrls.first : transportation.image,
        'imageUrls': transportation.imageUrls,
        'image': transportation.image,
        'rating': transportation.rating,
        'reviews': transportation.reviews,
        'amenities': transportation.amenities,
        'duration': transportation.duration,
        'minPrice': transportation.minPrice,
        'maxPrice': transportation.maxPrice,
        'currency': transportation.currency,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('transportations').doc(docId).update(transportData);
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Error updating transportation: ${e.toString()}';
      print('Error updating transportation: $e');
      rethrow;
    }
  }

  /// Delete a transportation (admin only)
  Future<void> deleteTransportation(String docId) async {
    try {
      isLoading.value = true;
      await _firestore.collection('transportations').doc(docId).delete();
      
      // Remove from local lists
      transportations.removeWhere((transport) => transport.id == docId);
      filteredTransportations.removeWhere((transport) => transport.id == docId);
      
      // Remove from firestoreDocIds map
      firestoreDocIds.removeWhere((key, value) => value == docId);
      
      isLoading.value = false;
      errorMessage.value = '';
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Error deleting transportation: ${e.toString()}';
      print('Error deleting transportation: $e');
      rethrow;
    }
  }

  /// Refresh transportation data
  Future<void> refresh() async {
    await loadTransportations();
  }

  /// Dispose controller resources
  @override
  void onClose() {
    _firestoreSubscription?.cancel();
    transportations.clear();
    filteredTransportations.clear();
    super.onClose();
  }
}
