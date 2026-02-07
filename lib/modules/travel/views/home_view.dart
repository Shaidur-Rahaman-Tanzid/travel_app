import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_app/core/constants/app_constants.dart';
import 'package:travel_app/modules/travel/controllers/favorites_controller.dart';
import 'package:travel_app/modules/travel/controllers/travel_controller.dart';
import 'package:travel_app/modules/travel/widgets/search_filter_bar.dart';
import 'package:travel_app/modules/travel/widgets/travel_card.dart';
import 'package:travel_app/modules/profile/views/profile_drawer.dart';
import 'package:travel_app/routes/app_routes.dart';

/// Home Screen - Displays list/grid of travel destinations
/// This is the main screen of the app showing all available travel destinations.
class HomeView extends GetView<TravelController> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.homeTitle),
        elevation: 0,
        centerTitle: false,
      ),
      drawer: const ProfileDrawer(),
      body: Obx(() {
        // Show loading indicator while fetching data
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Show error message if something went wrong
        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(controller.errorMessage.value),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: controller.refresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        // Display grid with search/filter/sort
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: CustomScrollView(
            slivers: [
              // Search and Filter Bar
              SliverToBoxAdapter(
                child: SearchFilterBar(),
              ),
              
              // Results count
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  child: Obx(() {
                    return Text(
                      '${controller.filteredTravels.length} destinations found',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    );
                  }),
                ),
              ),
              
              // Grid of travel destinations or empty state
              Obx(() {
                if (controller.filteredTravels.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.search_off_outlined,
                            size: 48,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text('No destinations match your filters'),
                        ],
                      ),
                    ),
                  );
                }
                
                return SliverPadding(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.53,
                      crossAxisSpacing: AppConstants.defaultPadding,
                      mainAxisSpacing: AppConstants.defaultPadding,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final travel = controller.filteredTravels[index];
                        return TravelCard(
                          key: ValueKey(travel.id),
                          travel: travel,
                          onTap: () {
                            // Navigate to details screen with travel ID
                            Get.toNamed(
                              AppRoutes.details,
                              arguments: travel.id,
                            );
                          },
                        );
                      },
                      childCount: controller.filteredTravels.length,
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      }),
      floatingActionButton: GetBuilder<FavoritesController>(
        init: Get.find<FavoritesController>(),
        builder: (favController) {
          return Obx(() {
            final count = favController.favorites.length;
            return FloatingActionButton(
              onPressed: () => Get.toNamed(AppRoutes.favorites),
              tooltip: 'My Favorites ($count)',
              child: Badge(
                label: Text(count.toString()),
                child: const Icon(Icons.favorite),
              ),
            );
          });
        },
      ),
    );
  }
}
