import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_app/core/constants/app_constants.dart';
import 'package:travel_app/modules/travel/controllers/favorites_controller.dart';
import 'package:travel_app/modules/travel/controllers/travel_controller.dart';
import 'package:travel_app/modules/travel/widgets/travel_card.dart';
import 'package:travel_app/routes/app_routes.dart';

/// Favorites View - Displays all saved favorite travel destinations
class FavoritesView extends StatelessWidget {
  const FavoritesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final favoritesController = Get.find<FavoritesController>();
    final travelController = Get.find<TravelController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        elevation: 0,
        centerTitle: false,
      ),
      body: Obx(() {
        if (favoritesController.favorites.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.favorite_border,
                  size: 48,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                const Text('No favorites yet'),
                const SizedBox(height: 8),
                Text(
                  'Add destinations to your favorites to see them here',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => Get.offNamed(AppRoutes.home),
                  icon: const Icon(Icons.explore),
                  label: const Text('Explore Destinations'),
                ),
              ],
            ),
          );
        }

        // Get all favorite travel destinations
        final favoriteTravels = favoritesController.favorites
            .map((id) => travelController.getTravelById(id))
            .whereType<dynamic>()
            .toList();

        return RefreshIndicator(
          onRefresh: () async {
            // Refresh logic here if needed
          },
          child: GridView.builder(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.597,
              crossAxisSpacing: AppConstants.defaultPadding,
              mainAxisSpacing: AppConstants.defaultPadding,
            ),
            itemCount: favoriteTravels.length,
            itemBuilder: (context, index) {
              final travel = favoriteTravels[index];
              return TravelCard(
                travel: travel,
                onTap: () {
                  Get.toNamed(
                    AppRoutes.details,
                    arguments: travel.id,
                  );
                },
              );
            },
          ),
        );
      }),
    );
  }
}
