import 'package:flutter/material.dart';

import '../../providers/restaurant_store.dart';
import '../../utils/formatters.dart';
import '../../widgets/rating_stars.dart';

/// Yorum detay ekranı: yorumun tamamı ve işletme yanıtı yazma formu.
class ReviewDetailScreen extends StatefulWidget {
  final int reviewId;

  const ReviewDetailScreen({super.key, required this.reviewId});

  @override
  State<ReviewDetailScreen> createState() => _ReviewDetailScreenState();
}

class _ReviewDetailScreenState extends State<ReviewDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _replyController = TextEditingController();

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = RestaurantStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final review = store.reviewById(widget.reviewId);
        if (review == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Yorum bulunamadı.')),
          );
        }
        final scheme = Theme.of(context).colorScheme;
        return Scaffold(
          appBar: AppBar(title: const Text('Yorum Detayı')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: scheme.primaryContainer,
                            child: Text(
                              review.customerName[0],
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  review.customerName,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(Fmt.timeAgo(review.date)),
                              ],
                            ),
                          ),
                          RatingStars(rating: review.rating.toDouble(), size: 20),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        review.comment,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (review.isReplied)
                Card(
                  color: scheme.primaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.storefront_rounded),
                    title: const Text('İşletme yanıtı'),
                    subtitle: Text(review.reply!),
                  ),
                )
              else
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Yanıt yaz',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _replyController,
                        maxLines: 4,
                        maxLength: 300,
                        decoration: const InputDecoration(
                          hintText: 'Müşteriye teşekkür edin veya sorunu açıklayın...',
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Yanıt boş olamaz.';
                          }
                          if (v.trim().length < 10) {
                            return 'Yanıt en az 10 karakter olmalı.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (!_formKey.currentState!.validate()) return;
                          store.replyToReview(
                            review.id,
                            _replyController.text.trim(),
                          );
                          FocusScope.of(context).unfocus();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Yanıt kaydedildi.')),
                          );
                        },
                        icon: const Icon(Icons.send_rounded),
                        label: const Text('Yanıtı Gönder'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
