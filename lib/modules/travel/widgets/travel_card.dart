import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_app/data/models/travel_model.dart';
import 'package:travel_app/modules/travel/controllers/favorites_controller.dart';
import 'package:travel_app/modules/travel/controllers/settings_controller.dart';

/// Travel card widget - Displays a single travel destination in list/grid view
class TravelCard extends StatelessWidget {
  final TravelModel travel;
  final VoidCallback onTap;
  final bool showImage;

  const TravelCard({
    Key? key,
    required this.travel,
    required this.onTap,
    this.showImage = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final favoritesController = Get.find<FavoritesController>();
    
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showImage)
              Stack(
                children: [
                  Hero(
                    tag: 'travel_${travel.id}',
                    child: Container(
                      width: double.infinity,
                      height: 130,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                        child: _buildImage(travel),
                      ),
                    ),
                  ),
                  // Favorite button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => favoritesController.toggleFavorite(travel.id),
                      child: Obx(() {
                        final isFavorite = favoritesController.getFavoriteObservable(travel.id).value;
                        return Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.8),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.grey[600],
                            size: 18,
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and country
                  Text(
                    travel.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    travel.country,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  
                  // Description
                  Text(
                    travel.description,
                    style: Theme.of(context).textTheme.labelMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  
                  // Reviews badge with rating and count - fetch independently per destination
                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _getReviewsStream(travel.id),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star,
                                size: 12,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'Loading...',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Colors.grey[600],
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final reviews = snapshot.data ?? [];
                      final avgRating = reviews.isEmpty
                          ? 0.0
                          : reviews.fold<double>(0, (sum, review) {
                              return sum + ((review['rating'] as num?)?.toDouble() ?? 0);
                            }) / reviews.length;

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: avgRating > 0
                              ? Colors.amber.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: avgRating > 0
                                ? Colors.amber.withOpacity(0.3)
                                : Colors.grey.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              size: 12,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              avgRating == 0
                                  ? 'No reviews'
                                  : '${avgRating.toStringAsFixed(1)} (${reviews.length})',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: avgRating > 0 ? Colors.amber[800] : Colors.grey[600],
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: GetBuilder<SettingsController>(
                          init: Get.find<SettingsController>(),
                          builder: (settingsCtrl) {
                            return Obx(() {
                              final isInPlan = settingsCtrl.isInTourPlan(travel.id);
                              return OutlinedButton.icon(
                                onPressed: () {
                                  if (isInPlan) {
                                    settingsCtrl.removeFromTourPlan(travel.id);
                                    Get.snackbar('Tour Plan', 'Removed from tour plan');
                                  } else {
                                    settingsCtrl.addToTourPlan(travel.id);
                                    Get.snackbar('Tour Plan', 'Added to tour plan');
                                  }
                                },
                                icon: Icon(isInPlan ? Icons.check_circle : Icons.add_circle_outline, size: 16),
                                label: Text(isInPlan ? 'In Plan' : 'Add Plan', style: const TextStyle(fontSize: 12)),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  backgroundColor: isInPlan 
                                    ? Theme.of(context).primaryColor.withOpacity(0.1)
                                    : null,
                                ),
                              );
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build image widget - tries network image first, falls back to local asset
  Widget _buildImage(TravelModel travel) {
    // Determine which image URL to use
    String? imageToUse;
    
    // Prefer imageUrls list first (if available)
    if (travel.imageUrls.isNotEmpty) {
      imageToUse = travel.imageUrls.first;
    } else if (travel.imageUrl != null && travel.imageUrl!.isNotEmpty) {
      imageToUse = travel.imageUrl;
    }

    // If imageUrl is available, try to load from network first
    if (imageToUse != null && imageToUse.isNotEmpty) {
      return Image.network(
        imageToUse,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          // Fallback to local asset on network error
          return Image.asset(
            travel.image,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[300],
                child: const Center(
                  child: Icon(Icons.image_not_supported_outlined),
                ),
              );
            },
          );
        },
      );
    }
    
    // Fallback to local asset if no imageUrl
    return Image.asset(
      travel.image,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[300],
          child: const Center(
            child: Icon(Icons.image_not_supported_outlined),
          ),
        );
      },
    );
  }

  /// Get reviews stream for a specific destination
  Stream<List<Map<String, dynamic>>> _getReviewsStream(String destinationId) {
    try {
      return FirebaseFirestore.instance
          .collection('destinations')
          .doc(destinationId)
          .collection('reviews')
          .snapshots()
          .map((snapshot) {
            final reviews = snapshot.docs
                .map((doc) => doc.data())
                .toList();
            
            // Sort by createdAt if available, otherwise keep original order
            reviews.sort((a, b) {
              final aTime = a['createdAt'] as Timestamp?;
              final bTime = b['createdAt'] as Timestamp?;
              
              if (aTime == null || bTime == null) return 0;
              return bTime.compareTo(aTime);
            });
            
            return reviews;
          });
    } catch (e) {
      print('Error fetching reviews: $e');
      return Stream.value([]);
    }
  }
}
