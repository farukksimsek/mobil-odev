import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/static_data.dart';
import '../../models/restaurant_table.dart';
import '../../providers/restaurant_store.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/load_state_view.dart';
import '../../widgets/occupancy_gauge.dart';
import '../../widgets/order_card.dart';
import '../../widgets/review_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../main_shell.dart';

/// Panel (ana ekran): doluluk, aktif sipariş, ciro ve puan özetini gösterir.
///
/// Veriler Provider'daki [RestaurantStore]'dan okunur; store değişince
/// (ör. yeni sipariş) ekran kendiliğinden yeniden çizilir.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Bir sayfa açar; geri dönüşte gelen mesajı (varsa) SnackBar ile gösterir.
  Future<void> _open(
    BuildContext context,
    String route, {
    Object? arguments,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await Navigator.pushNamed(
      context,
      route,
      arguments: arguments,
    );
    if (result is String) {
      messenger.showSnackBar(SnackBar(content: Text(result)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RestaurantStore>();

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Panel'),
        actions: [
          IconButton(
            tooltip: 'İstatistikler',
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () => _open(context, AppRoutes.statistics),
          ),
          IconButton(
            tooltip: 'Ayarlar',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _open(context, AppRoutes.settings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'home-fab',
        onPressed: () => _open(context, AppRoutes.addOrder),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Sipariş'),
      ),
      body: LoadStateView(
        builder: (context) {
          final latestOrders = store.orders.take(3).toList();
          final latestReview = store.reviews.isEmpty
              ? null
              : store.reviews.first;
          // Aşağı çekince veriler API'den yeniden yüklenir.
          return RefreshIndicator(
            onRefresh: store.loadAll,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: [
                Text(
                  StaticData.restaurantName,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                const _OccupancyCard(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        icon: Icons.receipt_long_rounded,
                        label: 'Aktif sipariş',
                        value: '${store.activeOrderCount}',
                        color: AppTheme.info,
                        onTap: () => MainShell.switchTab(context, 2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        icon: Icons.payments_rounded,
                        label: 'Günlük ciro',
                        value: Fmt.price(store.todayRevenue),
                        color: AppTheme.success,
                        onTap: () => _open(context, AppRoutes.statistics),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        icon: Icons.star_rounded,
                        label: 'Ort. puan',
                        value: store.averageRating.toStringAsFixed(1),
                        color: AppTheme.warning,
                        onTap: () => MainShell.switchTab(context, 3),
                      ),
                    ),
                  ],
                ),
                SectionHeader(
                  title: 'Son Siparişler',
                  actionText: 'Tümünü gör',
                  onAction: () => MainShell.switchTab(context, 2),
                ),
                for (final order in latestOrders) ...[
                  OrderCard(
                    order: order,
                    onTap: () =>
                        _open(context, AppRoutes.orderDetail, arguments: order),
                  ),
                  const SizedBox(height: 8),
                ],
                if (latestReview != null) ...[
                  SectionHeader(
                    title: 'Son Yorum',
                    actionText: 'Tümünü gör',
                    onAction: () => MainShell.switchTab(context, 3),
                  ),
                  ReviewCard(
                    review: latestReview,
                    onTap: () => _open(
                      context,
                      AppRoutes.reviewDetail,
                      arguments: latestReview,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Paneldeki büyük doluluk kartı.
class _OccupancyCard extends StatelessWidget {
  const _OccupancyCard();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RestaurantStore>();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => MainShell.switchTab(context, 1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              OccupancyGauge(rate: store.occupancyRate),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Anlık Doluluk',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${store.currentGuests} / ${store.totalCapacity} kişi',
                    ),
                    const SizedBox(height: 10),
                    _legend(
                      AppTheme.danger,
                      'Dolu',
                      store.countTables(TableStatus.occupied),
                    ),
                    _legend(
                      AppTheme.success,
                      'Boş',
                      store.countTables(TableStatus.empty),
                    ),
                    _legend(
                      AppTheme.warning,
                      'Rezerve',
                      store.countTables(TableStatus.reserved),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legend(Color color, String label, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text(
            '$count masa',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
