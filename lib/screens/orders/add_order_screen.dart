import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/menu_item.dart';
import '../../models/order.dart';
import '../../models/restaurant_table.dart';
import '../../providers/restaurant_store.dart';
import '../../widgets/load_state_view.dart';
import '../../utils/formatters.dart';

/// Yeni sipariş ekleme ekranı (form + doğrulama).
/// Masalar ekranından açılırsa masa numarası `initialTable` ile hazır gelir.
class AddOrderScreen extends StatefulWidget {
  final int? initialTable;

  const AddOrderScreen({super.key, this.initialTable});

  @override
  State<AddOrderScreen> createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends State<AddOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  late int? _tableNumber = widget.initialTable;

  bool _saving = false;

  /// Menüdeki ürün adı -> adet
  final Map<String, int> _quantities = {};

  List<MenuItem> get _menu => context.read<RestaurantStore>().menu;

  double get _total =>
      _menu.fold(0, (sum, m) => sum + m.price * (_quantities[m.name] ?? 0));

  int get _itemCount => _quantities.values.fold(0, (a, b) => a + b);

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState!.validate();
    if (_itemCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('En az bir ürün seçmelisiniz.')),
      );
      return;
    }
    if (!formValid) return;

    final order = Order(
      id: 0, // id'yi sunucu verir (POST /orders)
      tableNumber: _tableNumber!,
      createdAt: DateTime.now(),
      note: _noteController.text.trim(),
      items: [
        for (final m in _menu)
          if ((_quantities[m.name] ?? 0) > 0)
            OrderItem(
              name: m.name,
              quantity: _quantities[m.name]!,
              unitPrice: m.price,
            ),
      ],
    );
    setState(() => _saving = true);
    Order? created;
    final ok = await runApiAction(context, () async {
      created = await context.read<RestaurantStore>().addOrder(order);
    });
    if (!mounted) return;
    if (ok) {
      // Önceki ekrana dönülür ve gösterilecek mesaj geri gönderilir.
      Navigator.pop(context, 'Sipariş #${created!.id} oluşturuldu.');
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RestaurantStore>();
    final tables = store.tables;
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Sipariş')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _tableNumber,
              decoration: const InputDecoration(
                labelText: 'Masa',
                prefixIcon: Icon(Icons.table_restaurant_outlined),
              ),
              items: [
                for (final t in tables)
                  DropdownMenuItem(
                    value: t.number,
                    child: Text('Masa ${t.number} (${t.status.label})'),
                  ),
              ],
              onChanged: (v) => setState(() => _tableNumber = v),
              validator: (v) => v == null ? 'Lütfen bir masa seçin.' : null,
            ),
            const SizedBox(height: 20),
            Text('Menü', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (final m in store.menu)
                    ListTile(
                      title: Text(m.name),
                      subtitle: Text('${m.category} • ${Fmt.price(m.price)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: (_quantities[m.name] ?? 0) > 0
                                ? () => setState(
                                    () => _quantities[m.name] =
                                        (_quantities[m.name] ?? 0) - 1,
                                  )
                                : null,
                          ),
                          SizedBox(
                            width: 24,
                            child: Text(
                              '${_quantities[m.name] ?? 0}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () => setState(
                              () => _quantities[m.name] =
                                  (_quantities[m.name] ?? 0) + 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              maxLength: 120,
              decoration: const InputDecoration(
                labelText: 'Not (isteğe bağlı)',
                hintText: 'Ör. az pişmiş, soğansız...',
                prefixIcon: Icon(Icons.sticky_note_2_outlined),
              ),
              validator: (v) {
                if (v != null && v.trim().isNotEmpty && v.trim().length < 3) {
                  return 'Not en az 3 karakter olmalı.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$_itemCount ürün'),
                    Text(
                      Fmt.price(_total),
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 170,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: const Text('Siparişi Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
