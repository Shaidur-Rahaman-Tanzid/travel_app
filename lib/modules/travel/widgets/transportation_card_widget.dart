import 'package:flutter/material.dart';
import 'package:travel_app/data/models/transportation_model.dart';

/// Transportation Card Widget - Displays a card for a transportation option
class TransportationCardWidget extends StatelessWidget {
  final TransportationModel transportation;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;
  final bool isFavorite;

  const TransportationCardWidget({
    Key? key,
    required this.transportation,
    required this.onTap,
    this.onFavoriteTap,
    this.isFavorite = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          children: [
            // Image and content
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero image
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    image: DecorationImage(
                      image: _getImageProvider(),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Type badge
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getTypeColor(),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            transportation.type,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Transportation name
                      Text(
                        transportation.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Route
                      Row(
                        children: [
                          const Icon(
                            Icons.route,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${transportation.departureLocation} → ${transportation.arrivalLocation}',
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Price and Duration
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${transportation.currency} ${transportation.minPrice} - ${transportation.maxPrice}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          Text(
                            transportation.duration,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Favorite button
            if (onFavoriteTap != null)
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: onFavoriteTap,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.grey,
                      size: 20,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Get image provider for transportation image
  ImageProvider _getImageProvider() {
    try {
      if (transportation.imageUrl != null && transportation.imageUrl!.isNotEmpty && transportation.imageUrl!.startsWith('http')) {
        return NetworkImage(transportation.imageUrl!);
      } else if (transportation.image.isNotEmpty && transportation.image.startsWith('http')) {
        return NetworkImage(transportation.image);
      } else if (transportation.image.isNotEmpty) {
        return AssetImage(transportation.image);
      } else {
        return const AssetImage('assets/images/placeholder.png');
      }
    } catch (e) {
      return const AssetImage('assets/images/placeholder.png');
    }
  }

  /// Get color based on transportation type
  Color _getTypeColor() {
    switch (transportation.type) {
      case 'Train':
        return Colors.red;
      case 'Bus':
        return Colors.orange;
      case 'Ship':
        return Colors.blue;
      case 'Air':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
