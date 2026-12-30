import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/review.dart';
import '../../providers/restaurant_store.dart';
import '../../widgets/load_state_view.dart';
import '../../utils/formatters.dart';
import '../../widgets/rating_stars.dart';

/// Yorum detay ekranı: yorumun tamamı ve işletme yanıtı yazma formu.
/// Gösterilecek yorum önceki ekrandan `arguments` ile [review] olarak gelir;
/// ekran store'daki en güncel hâlini gösterir.
class ReviewDetailScreen extends StatefulWidget {
  final Review? review;

  const ReviewDetailScreen({super.key, this.review});

  @override
  State<ReviewDetailScreen> createState() => _ReviewDetailScreenState();
}

class _ReviewDetailScreenState extends State<ReviewDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _replyController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RestaurantStore>();
    final Review? found = widget.review == null
        ? (store.reviews.isEmpty ? null : store.reviews.first)
        : store.reviewById(widget.review!.id) ?? widget.review;
    if (found == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Yorum Detayı')),
        body: LoadStateView(
          builder: (_) => const Center(child: Text('Yorum bulunamadı.')),
        ),
      );
    }
    final review = found;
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
                      hintText:
                          'Müşteriye teşekkür edin veya sorunu açıklayın...',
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
                    onPressed: _sending
                        ? null
                        : () async {
                            if (!_formKey.currentState!.validate()) return;
                            FocusScope.of(context).unfocus();
                            setState(() => _sending = true);
                            // PUT /reviews/:id
                            await runApiAction(
                              context,
                              () =>
                                  context.read<RestaurantStore>().replyToReview(
                                    review.id,
                                    _replyController.text.trim(),
                                  ),
                              successMessage: 'Yanıt kaydedildi.',
                            );
                            if (mounted) setState(() => _sending = false);
                          },
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    label: const Text('Yanıtı Gönder'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
