/// Travel destination model containing all information about a travel place.
class TravelModel {
  final String id;
  final String name;
  final String country;
  final String description;
  final String longDescription;
  final String image;
  final double rating; // Deprecated: use reviews from Firestore instead
  final int reviews; // Deprecated: use reviews from Firestore instead
  final String bestTimeToVisit;
  final List<String> attractions;
  final String duration;
  final String category; // Beach, Mountain, City, Historical, etc.
  final String budget; // Low, Medium, High
  final String? imageUrl; // Network image URL for online support
  final List<String> imageUrls; // Multiple image URLs for carousel
  final double latitude; // Map latitude
  final double longitude; // Map longitude
  final String? estimateBudget; // Estimated budget for the trip

  /// Constructor for creating a travel destination.
  TravelModel({
    required this.id,
    required this.name,
    required this.country,
    required this.description,
    required this.longDescription,
    required this.image,
    this.rating = 0.0,
    this.reviews = 0,
    required this.bestTimeToVisit,
    required this.attractions,
    required this.duration,
    required this.category,
    required this.budget,
    this.imageUrl,
    this.imageUrls = const [],
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.estimateBudget,
  });

  /// Factory constructor to create TravelModel from JSON (for future API integration).
  factory TravelModel.fromJson(Map<String, dynamic> json) {
    return TravelModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      country: json['country'] as String? ?? '',
      description: json['description'] as String? ?? '',
      longDescription: json['longDescription'] as String? ?? '',
      image: json['image'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviews: json['reviews'] as int? ?? 0,
      bestTimeToVisit: json['bestTimeToVisit'] as String? ?? '',
      attractions: List<String>.from(json['attractions'] as List? ?? []),
      duration: json['duration'] as String? ?? '',
      category: json['category'] as String? ?? 'City',
      budget: json['budget'] as String? ?? 'Medium',
      imageUrl: json['imageUrl'] as String?,
      imageUrls: List<String>.from(json['imageUrls'] as List? ?? []),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      estimateBudget: json['estimateBudget'] as String?,
    );
  }

  /// Convert TravelModel to JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'country': country,
      'description': description,
      'longDescription': longDescription,
      'image': image,
      'rating': rating,
      'reviews': reviews,
      'bestTimeToVisit': bestTimeToVisit,
      'attractions': attractions,
      'duration': duration,
      'category': category,
      'budget': budget,
      'imageUrl': imageUrl,
      'imageUrls': imageUrls,
      'latitude': latitude,
      'longitude': longitude,
      'estimateBudget': estimateBudget,
    };
  }
}
