import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_app/data/models/user/user_model.dart';
import 'package:travel_app/modules/profile/services/user_service.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class ProfileController extends GetxController {
  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString successMessage = ''.obs;

  final ImagePicker _imagePicker = ImagePicker();
  Rx<File?> selectedImage = Rx<File?>(null);

  @override
  void onInit() {
    super.onInit();
    loadUserProfile();
  }

  /// Load user profile from Firestore
  Future<void> loadUserProfile() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Get current user ID from Firebase Auth
      final uid = _getUserId();
      if (uid == null) {
        // User not authenticated - this is fine
        return;
      }

      final userData = await UserService.getUser(uid);
      user.value = userData;
    } catch (e) {
      // Log error but don't crash the app
      print('Error loading user profile: $e');
      errorMessage.value = '';
    } finally {
      isLoading.value = false;
    }
  }

  /// Pick image from gallery or camera
  Future<void> pickProfileImage({required ImageSource source}) async {
    try {
      final pickedFile = await _imagePicker.pickImage(source: source);

      if (pickedFile != null) {
        selectedImage.value = File(pickedFile.path);
      }
    } catch (e) {
      errorMessage.value = 'Failed to pick image: $e';
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    required String fullName,
    required String phone,
    required String address,
    required String city,
    required String country,
    required String postalCode,
    required String bio,
    DateTime? dateOfBirth,
  }) async {
    try {
      isUpdating.value = true;
      errorMessage.value = '';
      successMessage.value = '';

      final uid = _getUserId();
      if (uid == null) {
        errorMessage.value = 'User not authenticated';
        return false;
      }

      String? photoUrl = user.value?.profilePhotoUrl;

      // Save new photo locally if selected
      if (selectedImage.value != null) {
        try {
          photoUrl = await _saveProfilePhotoLocally(
            uid: uid,
            imageFile: selectedImage.value!,
          );
          print('Photo saved locally: $photoUrl');
          successMessage.value = 'Profile updated with new photo!';
        } catch (e) {
          print('Error saving photo: $e');
          errorMessage.value = 'Warning: Photo could not be saved. Profile will be saved without photo.';
          // Continue without photo if save fails - user can retry later
        }
      }

      // Update user data
      final updateData = {
        'fullName': fullName,
        'phone': phone,
        'address': address,
        'city': city,
        'country': country,
        'postalCode': postalCode,
        'bio': bio,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        if (photoUrl != null) 'profilePhotoUrl': photoUrl,
      };

      await UserService.updateUser(uid: uid, data: updateData);

      // Reload user profile
      await loadUserProfile();
      selectedImage.value = null;
      successMessage.value = 'Profile updated! (Syncing in background if offline)';
      return true;
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.contains('Unable to establish connection')) {
        errorMessage.value = 'Working offline - changes will sync when connected';
      } else {
        errorMessage.value = 'Error updating profile. Please try again.';
      }
      print('Error: $e');
      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  /// Clear selected image
  void clearSelectedImage() {
    selectedImage.value = null;
  }

  /// Clear messages
  void clearMessages() {
    errorMessage.value = '';
    successMessage.value = '';
  }

  /// Get current user ID
  String? _getUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  /// Set user ID (to be called from AuthController)
  void setUserFromAuth(UserModel? userData) {
    user.value = userData;
  }

  /// Save profile photo locally to app's document directory
  Future<String> _saveProfilePhotoLocally({
    required String uid,
    required File imageFile,
  }) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final profileDir = Directory('${dir.path}/profile_photos');
      
      // Create directory if it doesn't exist
      if (!await profileDir.exists()) {
        await profileDir.create(recursive: true);
      }

      // Save with timestamp to avoid overwrites
      final fileName = 'profile_$uid.jpg';
      final filePath = '${profileDir.path}/$fileName';
      
      // Copy the picked image to app's document directory
      final savedImage = await imageFile.copy(filePath);
      
      print('Image saved to: ${savedImage.path}');
      return savedImage.path;
    } catch (e) {
      print('Error saving photo locally: $e');
      throw 'Failed to save photo locally: $e';
    }
  }
}
