import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/restaurant_store.dart';
import '../../routes/app_routes.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/load_state_view.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/review_card.dart';

/// Yorumlar ekranı: ortalama puan, puan dağılımı ve yorum listesi.
/// Puana göre filtreleme ve sıralama yapılabilir.
class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  int? _ratingFilter; // null = tümü
  bool _newestFirst = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Müşteri Yorumları'),
        actions: [
          IconButton(
            tooltip: _newestFirst ? 'En eski önce' : 'En yeni önce',
            icon: Icon(
              _newestFirst ? Icons.south_rounded : Icons.north_rounded,
            ),
            onPressed: () => setState(() => _newestFirst = !_newestFirst),
          ),
        ],
      ),
      body: LoadStateView(
        builder: (context) {
          final store = context.watch<RestaurantStore>();
          final all = store.reviews;
          final reviews =
              all
                  .where(
                    (r) => _ratingFilter == null || r.rating == _ratingFilter,
                  )
                  .toList()
                ..sort(
                  (a, b) => _newestFirst
                      ? b.date.compareTo(a.date)
                      : a.date.compareTo(b.date),
                );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          Text(
                            store.averageRating.toStringAsFixed(1),
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          RatingStars(rating: store.averageRating, size: 18),
                          const SizedBox(height: 4),
                          Text('${all.length} yorum'),
                        ],
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          children: [
                            for (var star = 5; star >= 1; star--)
                              _distributionRow(
                                star,
                                all.where((r) => r.rating == star).length,
                                all.length,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _chip('Tümü', null),
                    for (var s = 5; s >= 1; s--) _chip('$s', s),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (reviews.isEmpty)
                const EmptyState(
                  icon: Icons.reviews_outlined,
                  message: 'Bu puana ait yorum yok.',
                )
              else
                for (final r in reviews) ...[
                  ReviewCard(
                    review: r,
                    // Seçilen yorum nesnesi detay ekranına aktarılır.
                    // Yanıt eklenince store değişir ve liste kendiliğinden yenilenir.
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.reviewDetail,
                      arguments: r,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          );
        },
      ),
    );
  }

  Widget _distributionRow(int star, int count, int total) {
    final ratio = total == 0 ? 0.0 : count / total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 14, child: Text('$star')),
          const SizedBox(width: 6),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                color: const Color(0xFFFFB300),
                backgroundColor: const Color(0x33FFB300),
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(width: 18, child: Text('$count', textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  Widget _chip(String label, int? rating) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: rating == null
            ? null
            : const Icon(Icons.star_rounded, color: Color(0xFFFFB300)),
        label: Text(label),
        selected: _ratingFilter == rating,
        onSelected: (_) => setState(() => _ratingFilter = rating),
      ),
    );
  }
}
