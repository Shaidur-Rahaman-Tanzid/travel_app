import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_app/data/models/transportation_model.dart';
import 'package:travel_app/modules/travel/controllers/transportation_controller.dart';

/// Edit Transportation View - Admin only view to edit existing transportation options
class EditTransportationView extends StatefulWidget {
  const EditTransportationView({Key? key}) : super(key: key);

  @override
  State<EditTransportationView> createState() => _EditTransportationViewState();
}

class _EditTransportationViewState extends State<EditTransportationView> {
  final transportationController = Get.find<TransportationController>();
  
  late TransportationModel transportation;
  late String docId;
  
  late TextEditingController nameController;
  late TextEditingController departureLocationController;
  late TextEditingController arrivalLocationController;
  late TextEditingController descriptionController;
  late TextEditingController longDescriptionController;
  late TextEditingController imageController;
  late TextEditingController minPriceController;
  late TextEditingController maxPriceController;
  late TextEditingController durationController;
  
  late String selectedType;
  late String selectedCurrency;
  late List<String> amenities;
  late List<String> imageUrls;
  TextEditingController amenityController = TextEditingController();
  TextEditingController imageUrlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    
    transportation = Get.arguments as TransportationModel;
    docId = transportationController.getFirestoreDocId(transportation.name) ?? transportation.id;
    
    nameController = TextEditingController(text: transportation.name);
    departureLocationController = TextEditingController(text: transportation.departureLocation);
    arrivalLocationController = TextEditingController(text: transportation.arrivalLocation);
    descriptionController = TextEditingController(text: transportation.description);
    longDescriptionController = TextEditingController(text: transportation.longDescription);
    imageController = TextEditingController(text: transportation.image);
    minPriceController = TextEditingController(text: transportation.minPrice);
    maxPriceController = TextEditingController(text: transportation.maxPrice);
    durationController = TextEditingController(text: transportation.duration);
    
    selectedType = transportation.type;
    selectedCurrency = transportation.currency;
    amenities = List.from(transportation.amenities);
    imageUrls = List.from(transportation.imageUrls);
  }

  @override
  void dispose() {
    nameController.dispose();
    departureLocationController.dispose();
    arrivalLocationController.dispose();
    descriptionController.dispose();
    longDescriptionController.dispose();
    imageController.dispose();
    minPriceController.dispose();
    maxPriceController.dispose();
    durationController.dispose();
    amenityController.dispose();
    imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _updateTransportation() async {
    if (nameController.text.isEmpty || departureLocationController.text.isEmpty || arrivalLocationController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill in all required fields');
      return;
    }

    final updatedTransportation = TransportationModel(
      id: transportation.id,
      name: nameController.text,
      type: selectedType,
      departureLocation: departureLocationController.text,
      arrivalLocation: arrivalLocationController.text,
      description: descriptionController.text,
      longDescription: longDescriptionController.text,
      image: imageController.text,
      amenities: amenities,
      duration: durationController.text,
      minPrice: minPriceController.text,
      maxPrice: maxPriceController.text,
      currency: selectedCurrency,
      imageUrls: imageUrls,
    );

    try {
      await transportationController.updateTransportation(docId, updatedTransportation);
      Get.snackbar(
        '✓ Transportation Updated',
        '${updatedTransportation.name} has been updated successfully!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
      await Future.delayed(const Duration(milliseconds: 1500));
      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update transportation: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Transportation'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Transportation Name
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Transportation Name *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Transportation Type
            DropdownButtonFormField<String>(
              value: selectedType,
              decoration: InputDecoration(
                labelText: 'Type *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: ['Train', 'Bus', 'Ship', 'Air']
                  .map((type) => DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() => selectedType = value!);
              },
            ),
            const SizedBox(height: 16),

            // Departure Location
            TextField(
              controller: departureLocationController,
              decoration: InputDecoration(
                labelText: 'Departure Location *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Arrival Location
            TextField(
              controller: arrivalLocationController,
              decoration: InputDecoration(
                labelText: 'Arrival Location *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Duration
            TextField(
              controller: durationController,
              decoration: InputDecoration(
                labelText: 'Duration (e.g., 2 hours, 4 days)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: 'Short Description',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Long Description
            TextField(
              controller: longDescriptionController,
              decoration: InputDecoration(
                labelText: 'Long Description',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),

            // Image URL
            TextField(
              controller: imageController,
              decoration: InputDecoration(
                labelText: 'Image URL',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Min Price
            TextField(
              controller: minPriceController,
              decoration: InputDecoration(
                labelText: 'Min Price',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Max Price
            TextField(
              controller: maxPriceController,
              decoration: InputDecoration(
                labelText: 'Max Price',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Currency
            DropdownButtonFormField<String>(
              value: selectedCurrency,
              decoration: InputDecoration(
                labelText: 'Currency',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: ['USD', 'EUR', 'GBP', 'BDT', 'INR']
                  .map((curr) => DropdownMenuItem(
                        value: curr,
                        child: Text(curr),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() => selectedCurrency = value!);
              },
            ),
            const SizedBox(height: 16),

            // Image URLs
            Text(
              'Transportation Images',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: imageUrlController,
                    decoration: InputDecoration(
                      hintText: 'Add image URL',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (imageUrlController.text.isNotEmpty) {
                      setState(() {
                        imageUrls.add(imageUrlController.text);
                        imageUrlController.clear();
                      });
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (imageUrls.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${imageUrls.length} image(s) added',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: imageUrls.asMap().entries.map((entry) {
                      int idx = entry.key;
                      return Chip(
                        label: Text('Image ${idx + 1}'),
                        avatar: const Icon(Icons.image),
                        onDeleted: () {
                          setState(() => imageUrls.removeAt(idx));
                        },
                      );
                    }).toList(),
                  ),
                ],
              )
            else
              Text(
                'No images added yet',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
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
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: amenityController,
                    decoration: InputDecoration(
                      hintText: 'Add amenity (e.g., Wi-Fi, Food)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (amenityController.text.isNotEmpty) {
                      setState(() {
                        amenities.add(amenityController.text);
                        amenityController.clear();
                      });
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: amenities.map((amenity) {
                return Chip(
                  label: Text(amenity),
                  onDeleted: () {
                    setState(() => amenities.remove(amenity));
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Update Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _updateTransportation,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Update Transportation'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
