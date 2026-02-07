import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_app/modules/travel/controllers/edit_destination_controller.dart';

/// Edit Destination View - Form to edit existing travel destinations
/// Only accessible to admin users (dinmohammadalamin123@gmail.com)
class EditDestinationView extends GetView<EditDestinationController> {
  const EditDestinationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Destination'),
        elevation: 0,
        centerTitle: true,
      ),
      body: Obx(() {
        // Show loading while submitting
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name field
                _buildTextFormField(
                  label: 'Destination Name',
                  hint: 'e.g., Paris',
                  controller: controller.nameController,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Please enter destination name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Country field
                _buildTextFormField(
                  label: 'Country',
                  hint: 'e.g., France',
                  controller: controller.countryController,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Please enter country';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Short description field
                _buildTextFormField(
                  label: 'Short Description',
                  hint: 'Brief description of the destination',
                  controller: controller.descriptionController,
                  maxLines: 2,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Please enter short description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Long description field
                _buildTextFormField(
                  label: 'Detailed Description',
                  hint: 'Detailed information about the destination',
                  controller: controller.longDescriptionController,
                  maxLines: 4,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Please enter detailed description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Image URL field with preview
                _buildImageUrlField(context),
                const SizedBox(height: 16),

                // Multiple image URLs section
                _buildMultipleImageUrlsSection(context),
                const SizedBox(height: 16),

                // Category dropdown
                _buildCategoryDropdown(),
                const SizedBox(height: 16),

                // Budget dropdown
                _buildBudgetDropdown(),
                const SizedBox(height: 16),

                // Duration field
                _buildTextFormField(
                  label: 'Duration (days)',
                  hint: 'e.g., 5-7 days',
                  controller: controller.durationController,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Please enter duration';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Best time to visit field
                _buildTextFormField(
                  label: 'Best Time to Visit',
                  hint: 'e.g., April to June',
                  controller: controller.bestTimeToVisitController,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Please enter best time to visit';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Estimate Budget field
                _buildTextFormField(
                  label: 'Estimate Budget',
                  hint: 'e.g., \$500-\$1000 per person',
                  controller: controller.estimateBudgetController,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Please enter estimate budget';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Attractions field
                _buildTextFormField(
                  label: 'Attractions (comma-separated)',
                  hint: 'Eiffel Tower, Louvre Museum, Arc de Triomphe',
                  controller: controller.attractionsController,
                  maxLines: 3,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Please enter at least one attraction';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Update button
                SizedBox(
                  width: double.infinity,
                  child: Obx(() {
                    return ElevatedButton.icon(
                      onPressed: controller.isLoading.value
                          ? null
                          : controller.updateDestination,
                      icon: const Icon(Icons.save),
                      label: Obx(() {
                        return Text(
                          controller.isLoading.value
                              ? 'Updating Destination...'
                              : 'Update Destination',
                        );
                      }),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.blue.shade500,
                        foregroundColor: Colors.white,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),

                // Delete button
                SizedBox(
                  width: double.infinity,
                  child: Obx(() {
                    return ElevatedButton.icon(
                      onPressed: controller.isLoading.value
                          ? null
                          : () => controller.showDeleteDialog(),
                      icon: const Icon(Icons.delete),
                      label: const Text('Delete Destination'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.red.shade500,
                        foregroundColor: Colors.white,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),

                // Error message
                Obx(() {
                  if (controller.errorMessage.value.isNotEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        border: Border.all(color: Colors.red.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        controller.errorMessage.value,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),

                // Success message
                Obx(() {
                  if (controller.successMessage.value.isNotEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        border: Border.all(color: Colors.green.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        controller.successMessage.value,
                        style: TextStyle(color: Colors.green.shade700),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTextFormField({
    required String label,
    required String hint,
    required TextEditingController controller,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Category',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          return DropdownButtonFormField<String>(
            value: controller.selectedCategory.value.isEmpty
                ? null
                : controller.selectedCategory.value,
            items: controller.categories
                .map((cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(cat),
                    ))
                .toList(),
            onChanged: (value) {
              if (value != null) {
                controller.selectedCategory.value = value;
              }
            },
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              hintText: 'Select category',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select a category';
              }
              return null;
            },
          );
        }),
      ],
    );
  }

  Widget _buildBudgetDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Budget Level',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          return DropdownButtonFormField<String>(
            value: controller.selectedBudget.value.isEmpty
                ? null
                : controller.selectedBudget.value,
            items: controller.budgets
                .map((budget) => DropdownMenuItem(
                      value: budget,
                      child: Text(budget),
                    ))
                .toList(),
            onChanged: (value) {
              if (value != null) {
                controller.selectedBudget.value = value;
              }
            },
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              hintText: 'Select budget level',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select a budget level';
              }
              return null;
            },
          );
        }),
      ],
    );
  }

  Widget _buildImageUrlField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Image URL',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller.imageUrlController,
          decoration: InputDecoration(
            hintText: 'https://example.com/image.jpg',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            helperText: 'Must be a valid HTTPS URL',
          ),
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Please enter image URL';
            }
            if (!value!.startsWith('http')) {
              return 'Please enter a valid URL';
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        
        // Image Preview
        Obx(() {
          if (controller.imageUrlPreview.value.isNotEmpty &&
              controller.imageUrlPreview.value.startsWith('http'))
            return _buildImagePreview(controller.imageUrlPreview.value);
          else if (controller.imageUrlPreview.value.isNotEmpty)
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                border: Border.all(color: Colors.orange.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Enter a valid HTTPS URL to preview the image',
                style: TextStyle(fontSize: 12, color: Colors.orange),
              ),
            );
          else
          return
            const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildImagePreview(String imageUrl) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          imageUrl,
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              return child;
            }
            return Container(
              height: 200,
              color: Colors.grey.shade100,
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: 200,
              color: Colors.red.shade50,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_not_supported_outlined,
                      color: Colors.red.shade400,
                      size: 48,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Failed to load image',
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Please check the URL and ensure the image is publicly accessible',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMultipleImageUrlsSection(BuildContext context) {
    final imageUrlsController = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Multiple Image URLs',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: imageUrlsController,
                decoration: InputDecoration(
                  hintText: 'https://example.com/image.jpg',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: () {
                if (imageUrlsController.text.isNotEmpty &&
                    imageUrlsController.text.startsWith('http')) {
                  controller.addImageUrl(imageUrlsController.text.trim());
                  imageUrlsController.clear();
                } else {
                  Get.snackbar(
                    'Invalid URL',
                    'Please enter a valid HTTPS URL',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Image URLs list
        Obx(() {
          return controller.imageUrls.isEmpty
              ? Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      'No image URLs added yet',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.imageUrls.length,
                  itemBuilder: (context, index) {
                    final url = controller.imageUrls[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // URL and actions row
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Image ${index + 1}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        url,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                // Action buttons
                                if (index > 0)
                                  IconButton(
                                    icon: const Icon(Icons.arrow_upward),
                                    iconSize: 18,
                                    onPressed: () =>
                                        controller.moveImageUrlUp(index),
                                    tooltip: 'Move up',
                                  ),
                                if (index < controller.imageUrls.length - 1)
                                  IconButton(
                                    icon: const Icon(Icons.arrow_downward),
                                    iconSize: 18,
                                    onPressed: () =>
                                        controller.moveImageUrlDown(index),
                                    tooltip: 'Move down',
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  iconSize: 18,
                                  color: Colors.red,
                                  onPressed: () =>
                                      controller.removeImageUrl(index),
                                  tooltip: 'Delete',
                                ),
                              ],
                            ),
                            // Image preview
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                url,
                                height: 120,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    height: 120,
                                    color: Colors.grey.shade100,
                                    child: const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 120,
                                    color: Colors.red.shade50,
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.image_not_supported_outlined,
                                            color: Colors.red.shade400,
                                            size: 32,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Failed to load',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.red.shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
        }),
      ],
    );
  }
}
