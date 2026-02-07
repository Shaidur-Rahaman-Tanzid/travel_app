import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_app/core/constants/app_constants.dart';
import 'package:travel_app/modules/travel/controllers/transportation_controller.dart';
import 'package:travel_app/modules/travel/widgets/transportation_card_widget.dart';
import 'package:travel_app/routes/app_routes.dart';

/// Transportations View - Displays list of transportation options
class TransportationsView extends StatefulWidget {
  const TransportationsView({Key? key}) : super(key: key);

  @override
  State<TransportationsView> createState() => _TransportationsViewState();
}

class _TransportationsViewState extends State<TransportationsView> {
  final transportationController = Get.find<TransportationController>();
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transportation'),
        centerTitle: true,
        elevation: 0,
        actions: [
          if (FirebaseAuth.instance.currentUser?.email == AppConstants.adminEmail)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => Get.toNamed(AppRoutes.addTransportation),
              tooltip: 'Add Transportation',
            ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search field
                TextField(
                  controller: searchController,
                  onChanged: (value) => transportationController.searchTransportations(value),
                  decoration: InputDecoration(
                    hintText: 'Search transportation...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              searchController.clear();
                              transportationController.searchTransportations('');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                // Filter by type
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: transportationController.getTransportationTypes().length,
                    itemBuilder: (context, index) {
                      final type = transportationController.getTransportationTypes()[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Obx(
                          () => FilterChip(
                            label: Text(type),
                            selected: transportationController.selectedType.value == type,
                            onSelected: (_) => transportationController.filterByType(type),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          // Transportations list
          Expanded(
            child: Obx(
              () {
                if (transportationController.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (transportationController.filteredTransportations.isEmpty) {
                  return Center(
                    child: Text(
                      'No Transportation Available',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: transportationController.filteredTransportations.length,
                  itemBuilder: (context, index) {
                    final transportation = transportationController.filteredTransportations[index];
                    return TransportationCardWidget(
                      transportation: transportation,
                      onTap: () {
                        Get.toNamed(
                          AppRoutes.transportationDetails,
                          arguments: transportation.id,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
