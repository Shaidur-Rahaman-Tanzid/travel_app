import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_app/modules/travel/controllers/travel_controller.dart';

/// Search and Filter Bar Widget
class SearchFilterBar extends GetView<TravelController> {
  const SearchFilterBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search TextField
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: TextField(
            onChanged: controller.updateSearchQuery,
            decoration: InputDecoration(
              hintText: 'Search destinations...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: controller.searchQuery.value.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => controller.updateSearchQuery(''),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
        
        // Category Filter Chips
        SizedBox(
          height: 45,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            children: controller.getCategories().map((category) {
              return Obx(() {
                final isSelected = controller.selectedCategory.value == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) => controller.updateCategory(category),
                  ),
                );
              });
            }).toList(),
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Budget Filter + Sort Dropdown
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          child: Row(
            children: [
              // Budget Filter
              Expanded(
                child: Obx(() {
                  return DropdownButton<String>(
                    value: controller.selectedBudget.value,
                    isExpanded: true,
                    items: controller.getBudgets().map((budget) {
                      return DropdownMenuItem(
                        value: budget,
                        child: Text(budget),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        controller.updateBudget(value);
                      }
                    },
                  );
                }),
              ),
              const SizedBox(width: 12),
              
              // Sort Dropdown
              Expanded(
                child: Obx(() {
                  return DropdownButton<String>(
                    value: controller.sortBy.value,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                        value: 'Popularity',
                        child: Text('Popularity'),
                      ),
                      DropdownMenuItem(
                        value: 'Rating',
                        child: Text('Rating'),
                      ),
                      DropdownMenuItem(
                        value: 'Alphabetical',
                        child: Text('Alphabetical'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        controller.updateSortBy(value);
                      }
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
