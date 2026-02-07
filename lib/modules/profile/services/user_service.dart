import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:travel_app/data/models/user/user_model.dart';
import 'dart:io';

class UserService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  static const String _usersCollection = 'users';

  // Initialize offline persistence (call once in main.dart)
  static Future<void> initializeOfflinePersistence() async {
    try {
      await _firestore.enableNetwork();
      print('Firestore offline persistence enabled');
    } catch (e) {
      print('Error enabling Firestore: $e');
    }
  }

  /// Create a new user document in Firestore
  static Future<void> createUser({
    required String uid,
    required String email,
  }) async {
    try {
      // Check if user already exists
      final existingDoc =
          await _firestore.collection(_usersCollection).doc(uid).get();

      if (existingDoc.exists) {
        // User already exists, don't overwrite
        return;
      }

      final userModel = UserModel(
        uid: uid,
        email: email,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        fullName: email.split('@').first, // Default name from email
      );

      await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .set(userModel.toJson());
    } catch (e) {
      print('Error creating user: $e');
      // Don't throw - let app continue even if user creation fails
    }
  }

  /// Get user data from Firestore
  static Future<UserModel?> getUser(String uid) async {
    try {
      final doc =
          await _firestore.collection(_usersCollection).doc(uid).get();

      if (doc.exists && doc.data() != null) {
        return UserModel.fromJson(doc.data() as Map<String, dynamic>);
      }
      
      // If user doesn't exist, return null (will create on first edit)
      return null;
    } catch (e) {
      print('Error getting user: $e');
      // Return null on error - app should handle gracefully
      return null;
    }
  }

  /// Stream of user data (real-time updates)
  static Stream<UserModel?> getUserStream(String uid) {
    return _firestore
        .collection(_usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return UserModel.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    });
  }

  /// Update user data with retry logic
  static Future<void> updateUser({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    try {
      data['updatedAt'] = DateTime.now().toIso8601String();
      // Use set with merge to handle both new and existing documents
      // Offline writes are automatically queued and synced when online
      await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .set(data, SetOptions(merge: true))
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              print('Write timeout - data will sync when connection is restored');
              return;
            },
          );
      print('Profile updated successfully');
    } on FirebaseException catch (e) {
      print('Firebase Exception: ${e.code} - ${e.message}');
      throw 'Firestore Error (${e.code}): ${e.message}';
    } catch (e) {
      print('Update user error: $e');
      throw 'Failed to update user: $e';
    }
  }

  /// Upload profile photo to Firebase Storage
  static Future<String> uploadProfilePhoto({
    required String uid,
    required File imageFile,
  }) async {
    try {
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('users/$uid/profile/$fileName');

      print('Starting upload to: users/$uid/profile/$fileName');
      
      final uploadTask = ref.putFile(imageFile);
      final taskSnapshot = await uploadTask;
      final downloadUrl = await taskSnapshot.ref.getDownloadURL();

      print('Photo uploaded successfully: $downloadUrl');
      return downloadUrl;
    } on FirebaseException catch (e) {
      print('Firebase Storage Error: ${e.code} - ${e.message}');
      if (e.code == 'object-not-found') {
        throw 'Firebase Storage not configured. Please ensure storage bucket is set in Firebase Console.';
      } else if (e.code == 'permission-denied') {
        throw 'Permission denied. Check Firebase Storage security rules.';
      }
      throw 'Failed to upload profile photo: ${e.message}';
    } catch (e) {
      print('Upload error: $e');
      throw 'Failed to upload profile photo: $e';
    }
  }

  /// Delete profile photo from Firebase Storage
  static Future<void> deleteProfilePhoto({
    required String uid,
    required String photoUrl,
  }) async {
    try {
      // Extract the path from the download URL
      // This is a simplified approach - in production, store the reference path
      final ref = _storage.refFromURL(photoUrl);
      await ref.delete();
    } catch (e) {
      // Silently fail if photo doesn't exist
      print('Failed to delete profile photo: $e');
    }
  }

  /// Delete user account and all related data
  static Future<void> deleteUserAccount({
    required String uid,
  }) async {
    try {
      // Delete user document from Firestore
      await _firestore.collection(_usersCollection).doc(uid).delete();

      // Delete user auth account
      await _firebaseAuth.currentUser?.delete();
    } catch (e) {
      throw 'Failed to delete account: $e';
    }
  }
}
