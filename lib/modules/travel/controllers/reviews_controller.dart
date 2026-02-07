import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_app/data/models/review_model.dart';

/// Reviews Controller - Manages review operations for destinations
class ReviewsController extends GetxController {
  // Reactive variables
  final RxList<ReviewModel> reviews = <ReviewModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxDouble averageRating = 0.0.obs;
  
  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Fetch all reviews for a destination
  Future<void> fetchReviews(String destinationId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final snapshot = await _firestore
          .collection('destinations')
          .doc(destinationId)
          .collection('reviews')
          .orderBy('timestamp', descending: true)
          .get();

      final reviewsList = snapshot.docs
          .map((doc) => ReviewModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();

      reviews.value = reviewsList;
      _calculateAverageRating();
    } catch (e) {
      errorMessage.value = 'Error fetching reviews: ${e.toString()}';
      print('Error fetching reviews: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Add a new review for a destination
  Future<void> addReview({
    required String destinationId,
    required double rating,
    required String comment,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final user = _auth.currentUser;
      if (user == null) {
        errorMessage.value = 'Please log in to add a review';
        Get.snackbar('Error', 'Please log in to add a review');
        return;
      }

      // Check if user already has a review
      final existingReview = await _firestore
          .collection('destinations')
          .doc(destinationId)
          .collection('reviews')
          .where('userId', isEqualTo: user.uid)
          .limit(1)
          .get();

      if (existingReview.docs.isNotEmpty) {
        // Update existing review
        await _updateReview(
          destinationId: destinationId,
          reviewId: existingReview.docs.first.id,
          rating: rating,
          comment: comment,
        );
      } else {
        // Add new review
        final reviewRef = _firestore
            .collection('destinations')
            .doc(destinationId)
            .collection('reviews')
            .doc();

        final review = ReviewModel(
          id: reviewRef.id,
          userId: user.uid,
          userName: user.displayName ?? 'Anonymous',
          userEmail: user.email ?? '',
          rating: rating,
          comment: comment,
          timestamp: DateTime.now(),
        );

        await reviewRef.set(review.toJson());
        Get.snackbar('Success', 'Review added successfully!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white);
      }

      // Refresh reviews
      await fetchReviews(destinationId);
    } catch (e) {
      errorMessage.value = 'Error adding review: ${e.toString()}';
      Get.snackbar('Error', 'Failed to add review',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      print('Error adding review: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Update an existing review
  Future<void> _updateReview({
    required String destinationId,
    required String reviewId,
    required double rating,
    required String comment,
  }) async {
    try {
      await _firestore
          .collection('destinations')
          .doc(destinationId)
          .collection('reviews')
          .doc(reviewId)
          .update({
        'rating': rating,
        'comment': comment,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      Get.snackbar('Success', 'Review updated successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } catch (e) {
      print('Error updating review: $e');
      throw Exception('Failed to update review: $e');
    }
  }

  /// Delete a review
  Future<void> deleteReview({
    required String destinationId,
    required String reviewId,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        errorMessage.value = 'Please log in';
        return;
      }

      // Verify ownership
      final reviewDoc = await _firestore
          .collection('destinations')
          .doc(destinationId)
          .collection('reviews')
          .doc(reviewId)
          .get();

      if (reviewDoc.data()?['userId'] != user.uid) {
        errorMessage.value = 'You can only delete your own reviews';
        Get.snackbar('Error', 'You can only delete your own reviews');
        return;
      }

      await _firestore
          .collection('destinations')
          .doc(destinationId)
          .collection('reviews')
          .doc(reviewId)
          .delete();

      Get.snackbar('Success', 'Review deleted successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);

      // Refresh reviews
      await fetchReviews(destinationId);
    } catch (e) {
      errorMessage.value = 'Error deleting review: ${e.toString()}';
      print('Error deleting review: $e');
    }
  }

  /// Get current user's review for a destination (if any)
  ReviewModel? getUserReview(String destinationId) {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final userReview = reviews.firstWhereOrNull((r) => r.userId == user.uid);
      return userReview;
    } catch (e) {
      return null;
    }
  }

  /// Calculate average rating
  void _calculateAverageRating() {
    if (reviews.isEmpty) {
      averageRating.value = 0.0;
      return;
    }

    final totalRating = reviews.fold(0.0, (sum, review) => sum + review.rating);
    averageRating.value = totalRating / reviews.length;
  }

  /// Check if current user can add/edit review
  bool canUserReview() {
    return _auth.currentUser != null;
  }

  @override
  void onClose() {
    super.onClose();
  }
}
