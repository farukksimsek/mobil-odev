import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../../providers/restaurant_store.dart';
import '../../utils/formatters.dart';
import '../../widgets/status_chip.dart';

/// Sipariş detay ekranı: ürünler, toplam tutar, not ve durum güncelleme.
/// Hangi siparişin gösterileceği önceki ekrandan `orderId` ile aktarılır.
class OrderDetailScreen extends StatelessWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final store = RestaurantStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final order = store.orderById(orderId);
        if (order == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Sipariş bulunamadı.')),
          );
        }
        final color = StatusColors.order(order.status);
        return Scaffold(
          appBar: AppBar(
            title: Text('Sipariş #${order.id}'),
            actions: [
              IconButton(
                tooltip: 'Siparişi sil',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, order),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: color.withValues(alpha: 0.15),
                        foregroundColor: color,
                        child: const Icon(Icons.table_restaurant_rounded),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Masa ${order.tableNumber}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text('Saat ${Fmt.clock(order.createdAt)} • '
                                '${Fmt.timeAgo(order.createdAt)}'),
                          ],
                        ),
                      ),
                      StatusChip(label: order.status.label, color: color),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Ürünler', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (final item in order.items)
                      ListTile(
                        leading: CircleAvatar(child: Text('${item.quantity}x')),
                        title: Text(item.name),
                        subtitle: Text('Birim: ${Fmt.price(item.unitPrice)}'),
                        trailing: Text(
                          Fmt.price(item.total),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text(
                        'Toplam',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      trailing: Text(
                        Fmt.price(order.totalPrice),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (order.note.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.sticky_note_2_outlined),
                    title: const Text('Not'),
                    subtitle: Text(order.note),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text('Durumu güncelle', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in OrderStatus.values)
                    ChoiceChip(
                      label: Text(s.label),
                      selected: order.status == s,
                      onSelected: (_) {
                        store.updateOrderStatus(order.id, s);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Durum: ${s.label}')),
                        );
                      },
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Order order) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sipariş silinsin mi?'),
        content: Text('Sipariş #${order.id} kalıcı olarak silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.pop(context); // önce önceki ekrana dön
      RestaurantStore.instance.deleteOrder(order.id);
    }
  }
}
