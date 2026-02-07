import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:travel_app/core/constants/app_constants.dart';
import 'package:travel_app/modules/travel/controllers/favorites_controller.dart';
import 'package:travel_app/modules/travel/controllers/transportation_controller.dart';
import 'package:travel_app/modules/travel/widgets/image_carousel_widget.dart';
import 'package:travel_app/routes/app_routes.dart';

/// Transportation Details View - Displays detailed information about a transportation option
class TransportationDetailsView extends GetView<TransportationController> {
  const TransportationDetailsView({Key? key}) : super(key: key);

  /// Open Google Maps for the route
  Future<void> _openGoogleMaps(String routeInfo) async {
    final encodedQuery = Uri.encodeComponent(routeInfo);
    final googleMapsUrl = 'https://www.google.com/maps/search/$encodedQuery';
    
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

  /// Delete transportation (admin only)
  Future<void> _deleteTransportation(String transportName, String docId) async {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Transportation'),
        content: Text(
          'Are you sure you want to delete "$transportName"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await controller.deleteTransportation(docId);
              Get.back();
              Get.snackbar(
                'Success',
                'Transportation deleted successfully',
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
    final transportId = Get.arguments as String?;

    if (transportId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Transportation Details')),
        body: const Center(child: Text('Transportation not found')),
      );
    }

    return Obx(() {
      final transportation = controller.getTransportationById(transportId);

      if (transportation == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Transportation Details')),
          body: const Center(child: Text('Transportation not found')),
        );
      }

      // Check if user is admin
      final isAdmin = FirebaseAuth.instance.currentUser?.email == AppConstants.adminEmail;
      
      // Get Firestore document ID
      final docId = controller.getFirestoreDocId(transportation.name);

      return Scaffold(
        body: CustomScrollView(
          slivers: [
            // Sliver app bar with hero image
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: ImageCarouselWidget(
                  imageUrls: transportation.imageUrls.isNotEmpty 
                    ? transportation.imageUrls 
                    : [transportation.image],
                  fallbackAssetImage: 'assets/images/placeholder.png',
                ),
              ),
              actions: [
                if (isAdmin && docId != null)
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => Get.toNamed(
                      AppRoutes.editTransportation,
                      arguments: transportation,
                    ),
                    tooltip: 'Edit',
                  ),
                if (isAdmin && docId != null)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteTransportation(transportation.name, docId),
                    tooltip: 'Delete',
                  ),
              ],
            ),
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with name and rating
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                transportation.name,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    _getTypeIcon(transportation.type),
                                    color: Colors.orange,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    transportation.type,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.orange,
                                      fontWeight: FontWeight.bold,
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

                    // Rating section
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Icon(Icons.schedule, color: Colors.blue),
                              const SizedBox(height: 4),
                              Text(
                                transportation.duration,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Icon(Icons.attach_money, color: Colors.green),
                              const SizedBox(height: 4),
                              Text(
                                '${transportation.currency} ${transportation.minPrice}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Route information
                    Text(
                      'Route',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'From',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              Text(
                                transportation.departureLocation,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward, color: Colors.grey),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'To',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              Text(
                                transportation.arrivalLocation,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Description
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      transportation.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),

                    // Long Description
                    if (transportation.longDescription.isNotEmpty)
                      Text(
                        transportation.longDescription,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[700],
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Price Range
                    Text(
                      'Price Range',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        border: Border.all(color: Colors.green, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${transportation.currency} ${transportation.minPrice} - ${transportation.maxPrice}',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Amenities
                    Text(
                      'Amenities',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    transportation.amenities.isEmpty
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
                            children: transportation.amenities.map((amenity) {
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
                          transportation.departureLocation,
                        ),
                        icon: const Icon(Icons.map),
                        label: const Text('View Route on Map'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  /// Get icon based on transportation type
  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'Train':
        return Icons.train;
      case 'Bus':
        return Icons.directions_bus;
      case 'Ship':
        return Icons.directions_boat;
      case 'Air':
        return Icons.flight;
      default:
        return Icons.directions_car;
    }
  }
}
