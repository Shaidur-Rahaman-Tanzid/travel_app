import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_app/data/models/review_model.dart';

/// Review card widget - Display a single review
class ReviewCardWidget extends StatelessWidget {
  final ReviewModel review;
  final bool isCurrentUserReview;
  final VoidCallback? onEditPressed;
  final VoidCallback? onDeletePressed;

  const ReviewCardWidget({
    Key? key,
    required this.review,
    this.isCurrentUserReview = false,
    this.onEditPressed,
    this.onDeletePressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with name, rating, and actions
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User info and rating
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.userName,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          // Star rating
                          ...List.generate(5, (index) {
                            return Icon(
                              index < review.rating.toInt()
                                  ? Icons.star
                                  : Icons.star_border,
                              size: 16,
                              color: Colors.amber,
                            );
                          }),
                          const SizedBox(width: 8),
                          Text(
                            review.rating.toStringAsFixed(1),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Edit/Delete buttons (if current user)
                if (isCurrentUserReview)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEditPressed?.call();
                      } else if (value == 'delete') {
                        onDeletePressed?.call();
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            // Review comment
            Text(
              review.comment,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            // Timestamp
            Text(
              DateFormat('MMM dd, yyyy').format(review.timestamp),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.grey,
              ),
            ),
            if (review.updatedAt != null)
              Text(
                'Edited ${DateFormat('MMM dd, yyyy').format(review.updatedAt!)}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
