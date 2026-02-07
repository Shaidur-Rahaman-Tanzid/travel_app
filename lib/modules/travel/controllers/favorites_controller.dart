import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favorites Controller - Manages favorite travel destinations
/// Persists favorites using SharedPreferences
class FavoritesController extends GetxController {
  final RxList<String> favorites = <String>[].obs;
  final RxBool _isSaving = false.obs;
  final Map<String, RxBool> _favoriteMap = {}; // Map to track individual favorite states
  static const String _favoritesKey = 'favorites_list';

  @override
  void onInit() {
    super.onInit();
    _loadFavorites();
  }

  /// Get observable for a specific travel ID
  RxBool getFavoriteObservable(String travelId) {
    if (!_favoriteMap.containsKey(travelId)) {
      _favoriteMap[travelId] = false.obs;
    }
    return _favoriteMap[travelId]!;
  }

  /// Update the observable for a specific travel ID
  void _updateObservable(String travelId) {
    if (_favoriteMap.containsKey(travelId)) {
      _favoriteMap[travelId]!.value = favorites.contains(travelId);
    }
  }

  /// Load favorites from SharedPreferences
  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedFavorites = prefs.getStringList(_favoritesKey) ?? [];
      favorites.value = savedFavorites; // Already strings
      
      // Update all observables
      for (var id in favorites) {
        getFavoriteObservable(id).value = true;
      }
      
      print('Favorites loaded: ${favorites.length} items');
    } catch (e) {
      print('Error loading favorites: $e');
      // If SharedPreferences fails, just use empty list
      favorites.value = [];
    }
  }

  /// Save favorites to SharedPreferences
  Future<void> _saveFavorites() async {
    try {
      _isSaving.value = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favoritesKey, favorites);
      print('Favorites saved: ${favorites.length} items');
    } catch (e) {
      print('Error saving favorites: $e');
    } finally {
      _isSaving.value = false;
    }
  }

  /// Add a travel destination to favorites
  void addFavorite(String travelId) {
    _isSaving.value = true;
    
    if (!favorites.contains(travelId)) {
      favorites.add(travelId);
      _updateObservable(travelId);
      _saveFavorites();
      print('Added to favorites: $travelId');
    } else {
      print('Already in favorites: $travelId');
      _isSaving.value = false;
    }
  }

  /// Remove a travel destination from favorites
  void removeFavorite(String travelId) {
    _isSaving.value = true;
    
    if (favorites.contains(travelId)) {
      favorites.removeWhere((id) => id == travelId);
      _updateObservable(travelId);
      _saveFavorites();
      print('Removed from favorites: $travelId');
    } else {
      print('Not in favorites: $travelId');
      _isSaving.value = false;
    }
  }

  /// Toggle favorite status - with debounce to prevent rapid clicks
  void toggleFavorite(String travelId) {
    // If already saving, ignore the click
    if (_isSaving.value) {
      print('Save in progress, ignoring click for: $travelId');
      return;
    }

    if (isFavorite(travelId)) {
      removeFavorite(travelId);
    } else {
      addFavorite(travelId);
    }
  }

  /// Check if a travel destination is in favorites
  bool isFavorite(String travelId) {
    return favorites.contains(travelId);
  }

  /// Get number of favorites
  int getFavoritesCount() {
    return favorites.length;
  }

  /// Clear all favorites
  void clearFavorites() {
    favorites.clear();
    _favoriteMap.clear();
    _saveFavorites();
  }
}
