import 'package:flutter/material.dart';
import 'package:travel_app/data/models/hotel_model.dart';

/// Hotel Card Widget - Displays a card for a hotel
class HotelCardWidget extends StatelessWidget {
  final HotelModel hotel;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;
  final bool isFavorite;

  const HotelCardWidget({
    Key? key,
    required this.hotel,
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
                  // child: Stack(
                  //   children: [
                  //     // Rating badge
                  //     Positioned(
                  //       top: 8,
                  //       left: 8,
                  //       child: Container(
                  //         padding: const EdgeInsets.symmetric(
                  //           horizontal: 8,
                  //           vertical: 4,
                  //         ),
                  //         decoration: BoxDecoration(
                  //           color: Colors.black54,
                  //           borderRadius: BorderRadius.circular(6),
                  //         ),
                  //         child: Row(
                  //           mainAxisSize: MainAxisSize.min,
                  //           children: [
                  //             const Icon(
                  //               Icons.star,
                  //               color: Colors.amber,
                  //               size: 16,
                  //             ),
                  //             const SizedBox(width: 4),
                  //             Text(
                  //               hotel.rating.toStringAsFixed(1),
                  //               style: const TextStyle(
                  //                 color: Colors.white,
                  //                 fontWeight: FontWeight.bold,
                  //                 fontSize: 12,
                  //               ),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //     ),
                  //     // Price range badge
                  //     Positioned(
                  //       bottom: 8,
                  //       right: 8,
                  //       child: Container(
                  //         padding: const EdgeInsets.symmetric(
                  //           horizontal: 8,
                  //           vertical: 4,
                  //         ),
                  //         decoration: BoxDecoration(
                  //           color: _getPriceRangeColor(),
                  //           borderRadius: BorderRadius.circular(6),
                  //         ),
                  //         child: Text(
                  //           hotel.priceRange,
                  //           style: const TextStyle(
                  //             color: Colors.white,
                  //             fontWeight: FontWeight.bold,
                  //             fontSize: 12,
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hotel name
                      Text(
                        hotel.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Location
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              hotel.location,
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Price range
                      Text(
                        '${hotel.currency} ${hotel.minPrice} - ${hotel.maxPrice}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Favorite button
            // if (onFavoriteTap != null)
            //   Positioned(
            //     top: 8,
            //     right: 8,
            //     child: GestureDetector(
            //       onTap: onFavoriteTap,
            //       child: Container(
            //         padding: const EdgeInsets.all(8),
            //         decoration: BoxDecoration(
            //           color: Colors.white,
            //           shape: BoxShape.circle,
            //           boxShadow: [
            //             BoxShadow(
            //               color: Colors.black.withOpacity(0.2),
            //               blurRadius: 4,
            //             ),
            //           ],
            //         ),
            //         child: Icon(
            //           isFavorite ? Icons.favorite : Icons.favorite_border,
            //           color: isFavorite ? Colors.red : Colors.grey,
            //           size: 20,
            //         ),
            //       ),
            //     ),
            //   ),
          ],
        ),
      ),
    );
  }

  /// Get image provider for hotel image
  ImageProvider _getImageProvider() {
    try {
      if (hotel.imageUrl != null && hotel.imageUrl!.isNotEmpty && hotel.imageUrl!.startsWith('http')) {
        return NetworkImage(hotel.imageUrl!);
      } else if (hotel.image.isNotEmpty && hotel.image.startsWith('http')) {
        return NetworkImage(hotel.image);
      } else if (hotel.image.isNotEmpty) {
        return AssetImage(hotel.image);
      } else {
        return const AssetImage('assets/images/placeholder.png');
      }
    } catch (e) {
      return const AssetImage('assets/images/placeholder.png');
    }
  }
}
