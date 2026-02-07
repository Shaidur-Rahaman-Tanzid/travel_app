import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_app/modules/travel/controllers/hotel_controller.dart';
import 'package:travel_app/modules/travel/controllers/favorites_controller.dart';
import 'package:travel_app/modules/travel/widgets/hotel_card_widget.dart';
import 'package:travel_app/core/constants/app_constants.dart';

/// Hotels View - Displays list of hotels
class HotelsView extends GetView<HotelController> {
  const HotelsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(HotelController());
    final favoritesController = Get.find<FavoritesController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotels'),
        centerTitle: true,
        actions: [
          // Admin add button
          Builder(
            builder: (context) {
              final user = FirebaseAuth.instance.currentUser;
              final isAdmin = user?.email == 'dinmohammadalamin123@gmail.com';
              if (isAdmin) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: IconButton(
                    onPressed: () {
                      Get.toNamed('/add-hotel');
                    },
                    icon: const Icon(Icons.add),
                    tooltip: 'Add Hotel (Admin)',
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.hotels.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(controller.errorMessage.value),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.refresh(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        // Show empty state if no hotels are available
        if (controller.hotels.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.hotel,
                  size: 64,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 16),
                Text(
                  'No Hotels Available',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hotels will be available soon',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => controller.refresh(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              ],
            ),
          );
        }

        return CustomScrollView(
          slivers: [
            // Search and filter bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  children: [
                    // Search field
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search hotels...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) => controller.searchHotels(value),
                    ),
                    const SizedBox(height: 12),
                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          const Text('Price: '),
                          const SizedBox(width: 8),
                          ...controller.getPriceRanges().map((range) {
                            return Obx(() {
                              final isSelected =
                                  controller.selectedPriceRange.value == range;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(range),
                                  selected: isSelected,
                                  onSelected: (_) {
                                    controller.filterByPriceRange(range);
                                  },
                                ),
                              );
                            });
                          }).toList(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Hotels list
            if (controller.filteredHotels.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 48,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No hotels found',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (controller.searchQuery.value.isNotEmpty)
                        Text(
                          'Try adjusting your search or filters',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[500],
                          ),
                        ),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final hotel = controller.filteredHotels[index];
                    return Obx(() {
                      final isFavorite = favoritesController.isFavorite(hotel.id);
                      return HotelCardWidget(
                        hotel: hotel,
                        isFavorite: isFavorite,
                        onTap: () {
                          Get.toNamed('/hotel-details', arguments: hotel.id);
                        },
                        onFavoriteTap: () {
                          favoritesController.toggleFavorite(hotel.id);
                        },
                      );
                    });
                  },
                  childCount: controller.filteredHotels.length,
                ),
              ),
          ],
        );
      }),
    );
  }
}
