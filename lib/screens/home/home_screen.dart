import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../providers/restaurant_store.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/occupancy_gauge.dart';
import '../../widgets/order_card.dart';
import '../../widgets/review_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../main_shell.dart';

/// Panel (ana ekran): doluluk, aktif sipariş, ciro ve puan özetini gösterir.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = RestaurantStore.instance;
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Panel'),
        actions: [
          IconButton(
            tooltip: 'İstatistikler',
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.statistics),
          ),
          IconButton(
            tooltip: 'Ayarlar',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'home-fab',
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addOrder),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Sipariş'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final latestOrders = store.orders.take(3).toList();
          final latestReview = store.reviews.isEmpty ? null : store.reviews.first;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              Text(
                MockData.restaurantName,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              _OccupancyCard(store: store),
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
                      onTap: () => Navigator.pushNamed(context, AppRoutes.statistics),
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
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.orderDetail,
                    arguments: order.id,
                  ),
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
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.reviewDetail,
                    arguments: latestReview.id,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Paneldeki büyük doluluk kartı.
class _OccupancyCard extends StatelessWidget {
  final RestaurantStore store;

  const _OccupancyCard({required this.store});

  @override
  Widget build(BuildContext context) {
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
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text('${store.currentGuests} / ${store.totalCapacity} kişi'),
                    const SizedBox(height: 10),
                    _legend(AppTheme.danger, 'Dolu', store.occupiedTableCount),
                    _legend(AppTheme.success, 'Boş', store.emptyTableCount),
                    _legend(AppTheme.warning, 'Rezerve', store.reservedTableCount),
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
          Text('$count masa', style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
