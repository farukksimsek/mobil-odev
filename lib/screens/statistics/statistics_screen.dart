import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/static_data.dart';
import '../../models/order.dart';
import '../../providers/restaurant_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/section_header.dart';
import '../../widgets/simple_bar_chart.dart';
import '../../widgets/stat_card.dart';

/// İstatistikler ekranı: haftalık sipariş, saatlik doluluk ve
/// sipariş durumu dağılımı.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RestaurantStore>();
    final weekly = StaticData.weeklyOrderCounts;
    final weeklyTotal = weekly.fold(0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(title: const Text('İstatistikler')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: [
              StatCard(
                icon: Icons.receipt_long_rounded,
                label: 'Bu hafta sipariş',
                value: '$weeklyTotal',
                color: AppTheme.info,
              ),
              StatCard(
                icon: Icons.payments_rounded,
                label: 'Bugünkü ciro',
                value: Fmt.price(store.todayRevenue),
                color: AppTheme.success,
              ),
              StatCard(
                icon: Icons.groups_rounded,
                label: 'Anlık doluluk',
                value: Fmt.percent(store.occupancyRate),
                color: StatusColors.occupancy(store.occupancyRate),
              ),
              StatCard(
                icon: Icons.star_rounded,
                label: 'Ortalama puan',
                value: store.averageRating.toStringAsFixed(1),
                color: AppTheme.warning,
              ),
            ],
          ),
          const SectionHeader(title: 'Son 7 Gün Sipariş Sayısı'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SimpleBarChart(
                values: weekly,
                labels: const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
                color: AppTheme.brand,
              ),
            ),
          ),
          const SectionHeader(title: 'Saatlik Ortalama Doluluk (%)'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SimpleBarChart(
                values: StaticData.hourlyOccupancy,
                labels: [for (var h = 12; h < 24; h++) '$h'],
                color: AppTheme.info,
                valueLabel: (v) => '$v',
              ),
            ),
          ),
          const SectionHeader(title: 'Sipariş Durumları'),
          Card(
            child: Column(
              children: [
                for (final s in OrderStatus.values)
                  ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 6,
                      backgroundColor: StatusColors.order(s),
                    ),
                    title: Text(s.label),
                    trailing: Text(
                      '${store.orders.where((o) => o.status == s).length}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
