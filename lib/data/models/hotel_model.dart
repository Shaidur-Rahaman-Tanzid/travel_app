/// Hotel model containing all information about a hotel.
class HotelModel {
  final String id;
  final String name;
  final String location;
  final String description;
  final String longDescription;
  final String image;
  final double rating;
  final int reviews;
  final List<String> amenities;
  final String priceRange; // Budget, Mid-range, Luxury
  final String? imageUrl; // Network image URL for online support
  final List<String> imageUrls; // Multiple image URLs for carousel
  final String minPrice; // Minimum price per night
  final String maxPrice; // Maximum price per night
  final String currency; // Currency (e.g., USD, BDT)

  /// Constructor for creating a hotel.
  HotelModel({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.longDescription,
    required this.image,
    this.rating = 0.0,
    this.reviews = 0,
    required this.amenities,
    required this.priceRange,
    this.imageUrl,
    this.imageUrls = const [],
    required this.minPrice,
    required this.maxPrice,
    this.currency = 'USD',
  });

  /// Factory constructor to create HotelModel from JSON.
  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      location: json['location'] as String? ?? '',
      description: json['description'] as String? ?? '',
      longDescription: json['longDescription'] as String? ?? '',
      image: json['image'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviews: json['reviews'] as int? ?? 0,
      amenities: List<String>.from(json['amenities'] as List? ?? []),
      priceRange: json['priceRange'] as String? ?? 'Mid-range',
      imageUrl: json['imageUrl'] as String?,
      imageUrls: List<String>.from(json['imageUrls'] as List? ?? []),
      minPrice: json['minPrice'] as String? ?? '0',
      maxPrice: json['maxPrice'] as String? ?? '0',
      currency: json['currency'] as String? ?? 'USD',
    );
  }

  /// Convert HotelModel to JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'description': description,
      'longDescription': longDescription,
      'image': image,
      'rating': rating,
      'reviews': reviews,
      'amenities': amenities,
      'priceRange': priceRange,
      'imageUrl': imageUrl,
      'imageUrls': imageUrls,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'currency': currency,
    };
  }
}
