import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order.dart';
import '../../providers/restaurant_store.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/load_state_view.dart';
import '../../widgets/status_chip.dart';

/// Sipariş detay ekranı: ürünler, toplam tutar, not ve durum güncelleme.
///
/// Gösterilecek sipariş önceki ekrandan `arguments` ile gelir. Ekran, aynı
/// siparişin store'daki en güncel hâlini gösterir (durum değişince yenilenir).
/// Adres doğrudan açılırsa (ör. web) ilk sipariş gösterilir.
class OrderDetailScreen extends StatefulWidget {
  final Order? order;

  const OrderDetailScreen({super.key, this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool _busy = false;

  Future<void> _changeStatus(Order order, OrderStatus status) async {
    setState(() => _busy = true);
    // PUT /orders/:id
    await runApiAction(
      context,
      () => context.read<RestaurantStore>().updateOrderStatus(order.id, status),
      successMessage: 'Durum: ${status.label}',
    );
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _confirmDelete(Order order) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sipariş silinsin mi?'),
        content: Text('Sipariş #${order.id} silinecek.'),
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
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    // DELETE /orders/:id
    final deleted = await runApiAction(
      context,
      () => context.read<RestaurantStore>().deleteOrder(order.id),
    );
    if (!mounted) return;
    if (deleted) {
      Navigator.pop(context, 'Sipariş #${order.id} silindi.');
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RestaurantStore>();
    final Order? order = widget.order == null
        ? (store.orders.isEmpty ? null : store.orders.first)
        : store.orderById(widget.order!.id) ?? widget.order;

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sipariş')),
        body: LoadStateView(
          builder: (_) => const EmptyState(
            icon: Icons.receipt_long_outlined,
            message: 'Sipariş bulunamadı.',
          ),
        ),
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
            onPressed: _busy ? null : () => _confirmDelete(order),
          ),
        ],
        bottom: _busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(minHeight: 3),
              )
            : null,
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
                        Text(
                          'Saat ${Fmt.clock(order.createdAt)} • '
                          '${Fmt.timeAgo(order.createdAt)}',
                        ),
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
          Text(
            'Durumu güncelle',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in OrderStatus.values)
                ChoiceChip(
                  label: Text(s.label),
                  selected: order.status == s,
                  onSelected: _busy || order.status == s
                      ? null
                      : (_) => _changeStatus(order, s),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
