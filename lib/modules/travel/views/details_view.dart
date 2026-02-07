import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:travel_app/core/constants/app_constants.dart';
import 'package:travel_app/data/models/travel_model.dart';
import 'package:travel_app/modules/travel/controllers/favorites_controller.dart';
import 'package:travel_app/modules/travel/controllers/travel_controller.dart';
import 'package:travel_app/modules/travel/controllers/settings_controller.dart';
import 'package:travel_app/modules/travel/controllers/reviews_controller.dart';
import 'package:travel_app/modules/travel/widgets/destination_map_widget.dart';
import 'package:travel_app/modules/travel/widgets/image_carousel_widget.dart';
import 'package:travel_app/modules/travel/widgets/review_card_widget.dart';
import 'package:travel_app/modules/travel/widgets/review_input_widget.dart';

/// Details View - Displays detailed information about a travel destination
/// Features hero animation, full description, ratings, and attractions.
/// Real-time updates when destination data changes in Firestore
class DetailsView extends GetView<TravelController> {
  const DetailsView({Key? key}) : super(key: key);

  /// Open Google Maps for the destination
  Future<void> _openGoogleMaps(String destinationName) async {
    // Encode the destination name for URL
    final encodedDestination = Uri.encodeComponent(destinationName);
    final googleMapsUrl = 'https://www.google.com/maps/search/$encodedDestination';
    
    try {
      // Directly attempt to launch the URL without checking canLaunchUrl
      // This avoids the platform channel error
      await launchUrl(
        Uri.parse(googleMapsUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      log('Error launching Google Maps: $e');
      Get.snackbar(
        'Error',
        'Could not open Google Maps. Please make sure a browser is installed.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Delete destination (admin only)
  Future<void> _deleteDestination(String destinationName, String docId) async {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Destination'),
        content: Text(
          'Are you sure you want to delete "$destinationName"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              // Call controller method to delete the destination
              await controller.deleteDestination(docId);
              Get.back(); // Go back to previous screen after deletion
              Get.snackbar(
                'Success',
                'Destination deleted successfully',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get travel ID from route arguments
    final travelId = Get.arguments as String?;

    if (travelId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppConstants.detailsTitle)),
        body: const Center(child: Text('Travel destination not found')),
      );
    }

    // Watch the travels list for real-time updates
    return Obx(() {
      final travel = controller.getTravelById(travelId);

      if (travel == null) {
        return Scaffold(
          appBar: AppBar(title: const Text(AppConstants.detailsTitle)),
          body: const Center(child: Text('Travel destination not found')),
        );
      }

      return Scaffold(
        body: CustomScrollView(
          slivers: [
            // Sliver app bar with hero image and favorite button
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              actions: [
                // Google Maps button
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: IconButton(
                    onPressed: () => _openGoogleMaps(travel.name),
                    icon: const Icon(Icons.location_on),
                    tooltip: 'View on Google Maps',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GetBuilder<FavoritesController>(
                    init: Get.find<FavoritesController>(),
                    builder: (favController) {
                      return Obx(() {
                        final isFavorite = favController.isFavorite(travel.id);
                        return IconButton(
                          onPressed: () =>
                              favController.toggleFavorite(travel.id),
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.white,
                          ),
                        );
                      });
                    },
                  ),
                ),
                // Admin edit button
                Builder(
                  builder: (context) {
                    final user = FirebaseAuth.instance.currentUser;
                    final isAdmin = user?.email == 'dinmohammadalamin123@gmail.com';
                    if (isAdmin) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: IconButton(
                              onPressed: () {
                                // Get the Firestore doc ID from the controller
                                final docId = controller.getFirestoreDocId(
                                    travel.name);
                                Get.toNamed(
                                  '/edit-destination',
                                  arguments: {
                                    'destination': travel,
                                    'docId': docId ?? travel.name,
                                  },
                                );
                              },
                              icon: const Icon(Icons.edit),
                              tooltip: 'Edit Destination (Admin)',
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: IconButton(
                              onPressed: () {
                                // Get the Firestore doc ID from the controller
                                final docId = controller.getFirestoreDocId(
                                    travel.name);
                                _deleteDestination(travel.name, docId ?? travel.name);
                              },
                              icon: const Icon(Icons.delete),
                              tooltip: 'Delete Destination (Admin)',
                              color: Colors.red,
                            ),
                          ),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                title: Text(travel.name),
                background: ImageCarouselWidget(
                  imageUrls: travel.imageUrls,
                  imageUrl: travel.imageUrl,
                  fallbackAssetImage: travel.image,
                  height: 300,
                ),
              ),
            ),
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with name and location
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                travel.name,
                                style: Theme
                                    .of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    travel.country,
                                    style: Theme
                                        .of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Rating section
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                const Icon(Icons.schedule_outlined),
                                const SizedBox(height: 4),
                                Text(
                                  travel.duration,
                                  style: Theme
                                      .of(context)
                                      .textTheme
                                      .bodySmall,
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                const Icon(Icons.calendar_month_outlined),
                                const SizedBox(height: 4),
                                Tooltip(
                                  message: travel.bestTimeToVisit,
                                  child:  Text(
                                    travel.bestTimeToVisit,
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Description
                    Text(
                      'Description',
                      style: Theme
                          .of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      travel.longDescription,
                      style: Theme
                          .of(context)
                          .textTheme
                          .bodyMedium,
                    ),

                    const SizedBox(height: 24),

                    // Best time to visit
                    _InfoSection(
                      icon: Icons.calendar_month_outlined,
                      title: 'Best Time to Visit',
                      content: travel.bestTimeToVisit,
                    ),

                    const SizedBox(height: 16),

                    // Attractions
                    Text(
                      'Attractions & Activities',
                      style: Theme
                          .of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: travel.attractions.map((attraction) {
                        return Chip(
                          label: Text(attraction),
                          avatar: const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 32),

                    // Map section with nearby facilities
                    if (travel.latitude != 0.0 && travel.longitude != 0.0)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Location on Map',
                            style: Theme
                                .of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Facility search buttons
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () => _openGoogleMaps(
                                    'police stations near ${travel.name}',
                                  ),
                                  icon: const Icon(Icons.local_police),
                                  label: const Text('Police Stations'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue.shade600,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton.icon(
                                  onPressed: () => _openGoogleMaps(
                                    'hospitals near ${travel.name}',
                                  ),
                                  icon: const Icon(Icons.local_hospital),
                                  label: const Text('Hospitals'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          Container(
                            height: 300,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: DestinationMapWidget(
                                destinationName: travel.name,
                                latitude: travel.latitude,
                                longitude: travel.longitude,
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Location on Map',
                            style: Theme
                                .of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Facility search buttons
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () => _openGoogleMaps(
                                    'police stations near ${travel.name}',
                                  ),
                                  icon: const Icon(Icons.local_police),
                                  label: const Text('Police Stations'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue.shade600,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton.icon(
                                  onPressed: () => _openGoogleMaps(
                                    'hospitals near ${travel.name}',
                                  ),
                                  icon: const Icon(Icons.local_hospital),
                                  label: const Text('Hospitals'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                    // Reviews section
                    _buildReviewsSection(context, travel),
                    const SizedBox(height: 32),

                    // Action buttons
                    SizedBox(
                      width: double.infinity,
                      child: GetBuilder<SettingsController>(
                        init: Get.find<SettingsController>(),
                        builder: (settingsCtrl) {
                          return Obx(() {
                            final isInPlan = settingsCtrl.isInTourPlan(
                                travel.id);
                            return ElevatedButton.icon(
                              onPressed: () {
                                if (isInPlan) {
                                  settingsCtrl.removeFromTourPlan(travel.id);
                                  Get.snackbar(
                                      'Tour Plan', 'Removed from tour plan');
                                } else {
                                  settingsCtrl.addToTourPlan(travel.id);
                                  Get.snackbar(
                                      'Tour Plan', 'Added to tour plan');
                                }
                              },
                              icon: Icon(isInPlan ? Icons.check_circle : Icons
                                  .add_circle_outline),
                              label: Text(isInPlan
                                  ? 'In Tour Plan'
                                  : 'Add to Tour Plan'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isInPlan
                                    ? Colors.green
                                    : Colors.grey,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12),
                              ),
                            );
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  /// Build reviews section
  Widget _buildReviewsSection(BuildContext context, TravelModel travel) {
    return GetBuilder<ReviewsController>(
      init: ReviewsController(),
      builder: (reviewsController) {
        return FutureBuilder(
          future: Future.delayed(Duration.zero, () {
            reviewsController.fetchReviews(travel.id);
          }),
          builder: (context, snapshot) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Reviews header
                Text(
                  'Reviews',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // Average rating and count
                Obx(() {
                  final avgRating = reviewsController.averageRating.value;
                  final reviewCount = reviewsController.reviews.length;
                  
                  return Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Left side - Rating
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Overall Rating',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        avgRating == 0
                                            ? '-'
                                            : avgRating.toStringAsFixed(1),
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.amber[700],
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '/ 5.0',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              // Right side - Stars and Count
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  // Stars
                                  Row(
                                    children: List.generate(5, (index) {
                                      return Icon(
                                        index < avgRating
                                            ? Icons.star
                                            : Icons.star_border,
                                        size: 20,
                                        color: Colors.amber,
                                      );
                                    }),
                                  ),
                                  const SizedBox(height: 8),
                                  // Review count
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.blue.shade200,
                                      ),
                                    ),
                                    child: Text(
                                      '$reviewCount ${reviewCount == 1 ? 'review' : 'reviews'}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                        color: Colors.blue[700],
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),

                // Add review form (only if user is logged in)
                if (FirebaseAuth.instance.currentUser != null)
                  Obx(() {
                    final userReview =
                        reviewsController.getUserReview(travel.id);
                    return ReviewInputWidget(
                      destinationId: travel.id,
                      initialRating: userReview?.rating,
                      initialComment: userReview?.comment,
                      isEditing: userReview != null,
                      onSubmit: (rating, comment) {
                        reviewsController.addReview(
                          destinationId: travel.id,
                          rating: rating,
                          comment: comment,
                        );
                      },
                    );
                  }),
                if (FirebaseAuth.instance.currentUser == null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Center(
                        child: Text(
                          'Please log in to add a review',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                // Reviews list
                Obx(() {
                  if (reviewsController.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (reviewsController.reviews.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24.0),
                        child: Text(
                          'No reviews yet. Be the first to review!',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    );
                  }

                  final currentUserId =
                      FirebaseAuth.instance.currentUser?.uid;
                  return Column(
                    children: reviewsController.reviews.map((review) {
                      final isCurrentUserReview =
                          review.userId == currentUserId;
                      return ReviewCardWidget(
                        review: review,
                        isCurrentUserReview: isCurrentUserReview,
                        onEditPressed: isCurrentUserReview
                            ? () {
                                // Edit is handled through the form above
                              }
                            : null,
                        onDeletePressed: isCurrentUserReview
                            ? () {
                                Get.dialog(
                                  AlertDialog(
                                    title: const Text('Delete Review'),
                                    content: const Text(
                                        'Are you sure you want to delete this review?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Get.back(),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          reviewsController.deleteReview(
                                            destinationId: travel.id,
                                            reviewId: review.id,
                                          );
                                          Get.back();
                                        },
                                        child: const Text('Delete',
                                            style: TextStyle(
                                                color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            : null,
                      );
                    }).toList(),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }
}

/// Reusable info section widget
class _InfoSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _InfoSection({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(content, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

