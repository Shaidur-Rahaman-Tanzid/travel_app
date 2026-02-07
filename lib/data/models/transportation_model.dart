/// Transportation model containing all information about a transportation option.
class TransportationModel {
  final String id;
  final String name;
  final String type; // 'Train', 'Bus', 'Ship', 'Air'
  final String departureLocation;
  final String arrivalLocation;
  final String description;
  final String longDescription;
  final String image;
  final double rating;
  final int reviews;
  final List<String> amenities; // Wi-Fi, Food, Comfort seats, etc.
  final String duration; // Travel duration (e.g., "2 hours", "4 days")
  final String? imageUrl; // Network image URL for online support
  final List<String> imageUrls; // Multiple image URLs for carousel
  final String minPrice; // Minimum price
  final String maxPrice; // Maximum price
  final String currency; // Currency (e.g., USD, BDT)

  /// Constructor for creating a transportation.
  TransportationModel({
    required this.id,
    required this.name,
    required this.type,
    required this.departureLocation,
    required this.arrivalLocation,
    required this.description,
    required this.longDescription,
    required this.image,
    this.rating = 0.0,
    this.reviews = 0,
    required this.amenities,
    required this.duration,
    this.imageUrl,
    this.imageUrls = const [],
    required this.minPrice,
    required this.maxPrice,
    this.currency = 'USD',
  });

  /// Factory constructor to create TransportationModel from JSON.
  factory TransportationModel.fromJson(Map<String, dynamic> json) {
    return TransportationModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'Bus',
      departureLocation: json['departureLocation'] as String? ?? '',
      arrivalLocation: json['arrivalLocation'] as String? ?? '',
      description: json['description'] as String? ?? '',
      longDescription: json['longDescription'] as String? ?? '',
      image: json['image'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviews: json['reviews'] as int? ?? 0,
      amenities: List<String>.from(json['amenities'] as List? ?? []),
      duration: json['duration'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      imageUrls: List<String>.from(json['imageUrls'] as List? ?? []),
      minPrice: json['minPrice'] as String? ?? '0',
      maxPrice: json['maxPrice'] as String? ?? '0',
      currency: json['currency'] as String? ?? 'USD',
    );
  }

  /// Convert TransportationModel to JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'departureLocation': departureLocation,
      'arrivalLocation': arrivalLocation,
      'description': description,
      'longDescription': longDescription,
      'image': image,
      'rating': rating,
      'reviews': reviews,
      'amenities': amenities,
      'duration': duration,
      'imageUrl': imageUrl,
      'imageUrls': imageUrls,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'currency': currency,
    };
  }
}
