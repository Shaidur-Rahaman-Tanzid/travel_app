import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_app/data/models/hotel_model.dart';
import 'package:travel_app/modules/travel/controllers/hotel_controller.dart';

/// Edit Hotel View - Admin only view to edit hotels
class EditHotelView extends StatefulWidget {
  const EditHotelView({Key? key}) : super(key: key);

  @override
  State<EditHotelView> createState() => _EditHotelViewState();
}

class _EditHotelViewState extends State<EditHotelView> {
  final hotelController = Get.find<HotelController>();
  
  late HotelModel hotel;
  late String docId;
  
  late TextEditingController nameController;
  late TextEditingController locationController;
  late TextEditingController descriptionController;
  late TextEditingController longDescriptionController;
  late TextEditingController imageController;
  late TextEditingController minPriceController;
  late TextEditingController maxPriceController;
  
  late String selectedPriceRange;
  late String selectedCurrency;
  late List<String> amenities;
  late List<String> imageUrls;
  TextEditingController amenityController = TextEditingController();
  TextEditingController imageUrlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    hotel = args['hotel'];
    docId = args['docId'];
    
    nameController = TextEditingController(text: hotel.name);
    locationController = TextEditingController(text: hotel.location);
    descriptionController = TextEditingController(text: hotel.description);
    longDescriptionController = TextEditingController(text: hotel.longDescription);
    imageController = TextEditingController(text: hotel.image);
    minPriceController = TextEditingController(text: hotel.minPrice);
    maxPriceController = TextEditingController(text: hotel.maxPrice);
    
    selectedPriceRange = hotel.priceRange;
    selectedCurrency = hotel.currency;
    amenities = List.from(hotel.amenities);
    imageUrls = List.from(hotel.imageUrls);
  }

  @override
  void dispose() {
    nameController.dispose();
    locationController.dispose();
    descriptionController.dispose();
    longDescriptionController.dispose();
    imageController.dispose();
    minPriceController.dispose();
    maxPriceController.dispose();
    amenityController.dispose();
    imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _updateHotel() async {
    if (nameController.text.isEmpty || locationController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill in all required fields');
      return;
    }

    final updatedHotel = HotelModel(
      id: hotel.id,
      name: nameController.text,
      location: locationController.text,
      description: descriptionController.text,
      longDescription: longDescriptionController.text,
      image: imageController.text,
      amenities: amenities,
      priceRange: selectedPriceRange,
      minPrice: minPriceController.text,
      maxPrice: maxPriceController.text,
      currency: selectedCurrency,
      imageUrls: imageUrls,
    );

    try {
      await hotelController.updateHotel(docId, updatedHotel);
      Get.snackbar(
        '✓ Hotel Updated',
        '${updatedHotel.name} has been updated successfully!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
      await Future.delayed(const Duration(milliseconds: 1500));
      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update hotel: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Hotel'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hotel Name
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Hotel Name *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Location
            TextField(
              controller: locationController,
              decoration: InputDecoration(
                labelText: 'Location *',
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

            // Price Range
            DropdownButtonFormField<String>(
              value: selectedPriceRange,
              decoration: InputDecoration(
                labelText: 'Price Range',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: ['Budget', 'Mid-range', 'Luxury']
                  .map((range) => DropdownMenuItem(
                        value: range,
                        child: Text(range),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() => selectedPriceRange = value!);
              },
            ),
            const SizedBox(height: 16),

            // Min Price
            TextField(
              controller: minPriceController,
              decoration: InputDecoration(
                labelText: 'Min Price per Night',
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
                labelText: 'Max Price per Night',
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
              'Hotel Images',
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
                      hintText: 'Add amenity',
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
                onPressed: _updateHotel,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Update Hotel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
