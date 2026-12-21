import 'package:flutter/material.dart';

import '../models/review.dart';
import '../utils/formatters.dart';
import 'rating_stars.dart';

/// Yorum listesinde kullanılan müşteri yorumu kartı.
class ReviewCard extends StatelessWidget {
  final Review review;
  final VoidCallback? onTap;

  const ReviewCard({super.key, required this.review, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: scheme.primaryContainer,
                    child: Text(review.customerName[0]),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.customerName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        RatingStars(rating: review.rating.toDouble()),
                      ],
                    ),
                  ),
                  Text(
                    Fmt.timeAgo(review.date),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(review.comment, maxLines: 3, overflow: TextOverflow.ellipsis),
              if (review.isReplied) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.reply_rounded, size: 16, color: scheme.primary),
                    const SizedBox(width: 4),
                    Text(
                      'Yanıtlandı',
                      style: TextStyle(color: scheme.primary, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
