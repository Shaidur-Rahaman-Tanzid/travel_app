import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:travel_app/core/constants/app_constants.dart';
import 'package:travel_app/modules/travel/controllers/hotel_controller.dart';
import 'package:travel_app/modules/travel/widgets/image_carousel_widget.dart';

/// Hotel Details View - Displays detailed information about a hotel
class HotelDetailsView extends GetView<HotelController> {
  const HotelDetailsView({Key? key}) : super(key: key);

  /// Open Google Maps for the hotel location
  Future<void> _openGoogleMaps(String hotelName) async {
    final encodedHotel = Uri.encodeComponent(hotelName);
    final googleMapsUrl = 'https://www.google.com/maps/search/$encodedHotel';
    
    try {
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

  /// Delete hotel (admin only)
  Future<void> _deleteHotel(String hotelName, String docId) async {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Hotel'),
        content: Text(
          'Are you sure you want to delete "$hotelName"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await controller.deleteHotel(docId);
              Get.back();
              Get.snackbar(
                'Success',
                'Hotel deleted successfully',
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
    final hotelId = Get.arguments as String?;

    if (hotelId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hotel Details')),
        body: const Center(child: Text('Hotel not found')),
      );
    }

    return Obx(() {
      final hotel = controller.getHotelById(hotelId);

      if (hotel == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Hotel Details')),
          body: const Center(child: Text('Hotel not found')),
        );
      }

      return Scaffold(
        body: CustomScrollView(
          slivers: [
            // Sliver app bar with hero image
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              actions: [
                // Google Maps button
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: IconButton(
                    onPressed: () => _openGoogleMaps(hotel.name),
                    icon: const Icon(Icons.location_on),
                    tooltip: 'View on Google Maps',
                  ),
                ),
                // Favorite button
                // Padding(
                //   padding: const EdgeInsets.all(8.0),
                //   child: GetBuilder<FavoritesController>(
                //     init: Get.find<FavoritesController>(),
                //     builder: (favController) {
                //       return Obx(() {
                //         final isFavorite = favController.isFavorite(hotel.id);
                //         return IconButton(
                //           onPressed: () =>
                //               favController.toggleFavorite(hotel.id),
                //           icon: Icon(
                //             isFavorite ? Icons.favorite : Icons.favorite_border,
                //             color: isFavorite ? Colors.red : Colors.white,
                //           ),
                //         );
                //       });
                //     },
                //   ),
                // ),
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
                                final docId = controller.getFirestoreDocId(hotel.name);
                                Get.toNamed(
                                  '/edit-hotel',
                                  arguments: {
                                    'hotel': hotel,
                                    'docId': docId ?? hotel.name,
                                  },
                                );
                              },
                              icon: const Icon(Icons.edit),
                              tooltip: 'Edit Hotel (Admin)',
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: IconButton(
                              onPressed: () {
                                final docId = controller.getFirestoreDocId(hotel.name);
                                _deleteHotel(hotel.name, docId ?? hotel.name);
                              },
                              icon: const Icon(Icons.delete),
                              tooltip: 'Delete Hotel (Admin)',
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
                title: Text(hotel.name),
                background: ImageCarouselWidget(
                  imageUrls: hotel.imageUrls,
                  imageUrl: hotel.imageUrl,
                  fallbackAssetImage: hotel.image,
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
                                hotel.name,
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
                                  Expanded(
                                    child: Text(
                                      hotel.location,
                                      style: Theme
                                          .of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Rating and price section
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                const Icon(Icons.attach_money, color: Colors.green),
                                const SizedBox(height: 4),
                                Text(
                                  '${hotel.currency} ${hotel.minPrice}',
                                  style: Theme
                                      .of(context)
                                      .textTheme
                                      .bodySmall,
                                ),
                                Text(
                                  'per night',
                                  style: Theme
                                      .of(context)
                                      .textTheme
                                      .labelSmall,
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                const Icon(Icons.local_offer, color: Colors.blue),
                                const SizedBox(height: 4),
                                Text(
                                  hotel.priceRange,
                                  style: Theme
                                      .of(context)
                                      .textTheme
                                      .bodySmall,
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
                      'About',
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
                      hotel.longDescription,
                      style: Theme
                          .of(context)
                          .textTheme
                          .bodyMedium,
                    ),

                    const SizedBox(height: 24),

                    // Price Range
                    _InfoSection(
                      icon: Icons.price_change,
                      title: 'Price Range',
                      content: '${hotel.currency} ${hotel.minPrice} - ${hotel.maxPrice} per night',
                    ),

                    const SizedBox(height: 16),

                    // Amenities
                    Text(
                      'Amenities',
                      style: Theme
                          .of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    hotel.amenities.isEmpty
                        ? Text(
                            'No amenities listed',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          )
                        : Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: hotel.amenities.map((amenity) {
                              return Chip(
                                label: Text(amenity),
                                avatar: const Icon(
                                  Icons.check_circle_outline,
                                  size: 18,
                                ),
                              );
                            }).toList(),
                          ),

                    const SizedBox(height: 32),

                    // Action buttons
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _openGoogleMaps(
                          'restaurants near ${hotel.name}',
                        ),
                        icon: const Icon(Icons.restaurant),
                        label: const Text('Find Nearby Restaurants'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _openGoogleMaps(hotel.name),
                        icon: const Icon(Icons.location_on),
                        label: const Text('View on Google Maps'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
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
