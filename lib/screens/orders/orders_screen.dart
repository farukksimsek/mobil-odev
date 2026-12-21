import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../../providers/restaurant_store.dart';
import '../../routes/app_routes.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/order_card.dart';

/// Siparişler ekranı: siparişleri listeler; masa numarası / sipariş no ile
/// arama ve duruma göre filtreleme yapılabilir.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _searchController = TextEditingController();
  OrderStatus? _filter; // null = Tümü
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Order> _applyFilters(List<Order> orders) {
    return orders.where((o) {
      final matchesStatus = _filter == null || o.status == _filter;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          o.id.toString().contains(q) ||
          'masa ${o.tableNumber}'.contains(q) ||
          o.tableNumber.toString() == q ||
          o.items.any((i) => i.name.toLowerCase().contains(q));
      return matchesStatus && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = RestaurantStore.instance;
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Siparişler')),
      floatingActionButton: FloatingActionButton(
        heroTag: 'orders-fab',
        tooltip: 'Yeni sipariş',
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addOrder),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Sipariş no, masa veya ürün ara',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip('Tümü', null),
                for (final s in OrderStatus.values) _chip(s.label, s),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: store,
              builder: (context, _) {
                final orders = _applyFilters(store.orders);
                if (orders.isEmpty) {
                  return const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    message: 'Aramanıza uygun sipariş bulunamadı.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: orders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => OrderCard(
                    order: orders[i],
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.orderDetail,
                      arguments: orders[i].id,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, OrderStatus? status) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == status,
        onSelected: (_) => setState(() => _filter = status),
      ),
    );
  }
}
