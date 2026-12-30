import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/restaurant_table.dart';
import '../../providers/restaurant_store.dart';
import '../../routes/app_routes.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/load_state_view.dart';
import '../../widgets/table_tile.dart';

/// Masalar / Doluluk ekranı: masaların durumunu ızgara halinde gösterir,
/// duruma göre filtreleme ve masa durumunu güncelleme imkânı sunar.
class TablesScreen extends StatefulWidget {
  const TablesScreen({super.key});

  @override
  State<TablesScreen> createState() => _TablesScreenState();
}

class _TablesScreenState extends State<TablesScreen> {
  TableStatus? _filter; // null = Tümü

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RestaurantStore>();
    final tables = store.tables
        .where((t) => _filter == null || t.status == _filter)
        .toList();
    final rate = store.occupancyRate;
    final color = StatusColors.occupancy(rate);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Masalar / Doluluk')),
      body: LoadStateView(
        builder: (context) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Kişi kapasitesine göre doluluk',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            Fmt.percent(rate),
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: rate,
                          minHeight: 10,
                          color: color,
                          backgroundColor: color.withValues(alpha: 0.15),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${store.currentGuests} misafir • '
                        '${store.countTables(TableStatus.occupied)} dolu, '
                        '${store.countTables(TableStatus.empty)} boş, '
                        '${store.countTables(TableStatus.reserved)} rezerve masa',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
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
                  for (final s in TableStatus.values) _chip(s.label, s),
                ],
              ),
            ),
            Expanded(
              child: tables.isEmpty
                  ? const EmptyState(
                      icon: Icons.table_restaurant_outlined,
                      message: 'Bu filtreye uygun masa yok.',
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      // Ekran genişledikçe sütun sayısı otomatik artar.
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 130,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.8,
                          ),
                      itemCount: tables.length,
                      itemBuilder: (context, i) => TableTile(
                        table: tables[i],
                        onTap: () => _showTableSheet(tables[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, TableStatus? status) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == status,
        onSelected: (_) => setState(() => _filter = status),
      ),
    );
  }

  /// Masaya dokunulunca açılan alt sayfa: durum ve kişi sayısı güncellenir.
  void _showTableSheet(RestaurantTable table) {
    var status = table.status;
    var guests = table.guestCount == 0 ? 1 : table.guestCount;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      // Alt sayfanın kendi içinde değişen durumu için StatefulBuilder.
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Masa ${table.number} (${table.capacity} kişilik)',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              SegmentedButton<TableStatus>(
                segments: [
                  for (final s in TableStatus.values)
                    ButtonSegment(value: s, label: Text(s.label)),
                ],
                selected: {status},
                onSelectionChanged: (v) =>
                    setSheetState(() => status = v.first),
              ),
              if (status == TableStatus.occupied) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(child: Text('Misafir sayısı')),
                    IconButton.filledTonal(
                      onPressed: guests > 1
                          ? () => setSheetState(() => guests--)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '$guests',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: guests < table.capacity
                          ? () => setSheetState(() => guests++)
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  // Değişiklik API'ye gönderilir (PUT /tables/:id).
                  // Store güncellenince ızgara ve doluluk oranı kendiliğinden yenilenir.
                  runApiAction(
                    this.context,
                    () => this.context.read<RestaurantStore>().updateTable(
                      table.id,
                      status,
                      guests,
                    ),
                    successMessage: 'Masa ${table.number} güncellendi.',
                  );
                },
                child: const Text('Kaydet'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  Navigator.pop(sheetContext);
                  // Masa numarası yeni sipariş ekranına aktarılır.
                  final result = await Navigator.pushNamed(
                    this.context,
                    AppRoutes.addOrder,
                    arguments: table.number,
                  );
                  if (!mounted) return;
                  if (result is String) {
                    ScaffoldMessenger.of(this.context)
                        .showSnackBar(SnackBar(content: Text(result)));
                  }
                },
                icon: const Icon(Icons.add_shopping_cart_rounded),
                label: const Text('Bu masaya sipariş ekle'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
