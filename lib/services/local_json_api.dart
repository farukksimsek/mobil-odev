import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/restaurant_table.dart';
import '../models/review.dart';
import 'restaurant_api.dart';

/// İnternet ve hesap gerektirmeyen "sahte REST API".
///
/// `assets/data/` altındaki JSON dosyalarını ilk istekte okur ve bellekte
/// bir sunucu gibi tutar. Gerçek API'deki gibi:
///  * her istek kısa bir gecikmeyle yanıt verir,
///  * veriler JSON (Map) olarak tutulur ve `fromJson` ile modele çevrilir,
///  * POST ile eklenen siparişe yeni id verilir.
/// Uygulama kapanınca veriler ilk hâline döner (kalıcılık Aşama 3'te).
class LocalJsonApi implements RestaurantApi {
  final AssetBundle _bundle;
  final Duration delay;

  LocalJsonApi({
    AssetBundle? bundle,
    this.delay = const Duration(milliseconds: 400),
  }) : _bundle = bundle ?? rootBundle;

  final Map<String, List<Map<String, dynamic>>> _db = {};

  /// Bir kaynağı (tables, orders, ...) ilk kullanımda JSON dosyasından yükler.
  Future<List<Map<String, dynamic>>> _resource(String name) async {
    await Future.delayed(delay); // ağ gecikmesini taklit eder
    if (!_db.containsKey(name)) {
      final text = await _bundle.loadString('assets/data/$name.json');
      final list = (jsonDecode(text) as List).cast<Map<String, dynamic>>();
      _db[name] = list;
      if (name == 'orders' || name == 'reviews') _shiftDatesToToday();
    }
    return _db[name]!;
  }

  /// Örnek dosyalardaki tarihler sabittir. Demo sırasında "5 dk önce" gibi
  /// gerçekçi görünmesi için tarihler bugüne kaydırılır.
  void _shiftDatesToToday() {
    const sample = '2026-12-21T14:00:00';
    final offset = DateTime.now().difference(DateTime.parse(sample));
    for (final entry in {'orders': 'createdAt', 'reviews': 'date'}.entries) {
      for (final row in _db[entry.key] ?? const <Map<String, dynamic>>[]) {
        if (row['_shifted'] == true) continue;
        final d = DateTime.tryParse(row[entry.value]?.toString() ?? '');
        if (d != null) row[entry.value] = d.add(offset).toIso8601String();
        row['_shifted'] = true;
      }
    }
  }

  Future<Map<String, dynamic>> _replace(
    String name,
    Map<String, dynamic> json,
  ) async {
    final rows = await _resource(name);
    final i = rows.indexWhere(
      (r) => r['id'].toString() == json['id'].toString(),
    );
    if (i == -1) {
      throw const ApiException('Kayıt bulunamadı (404).', statusCode: 404);
    }
    rows[i] = {...rows[i], ...json};
    return rows[i];
  }

  @override
  Future<List<RestaurantTable>> fetchTables() async =>
      (await _resource('tables')).map(RestaurantTable.fromJson).toList();

  @override
  Future<RestaurantTable> updateTable(RestaurantTable table) async =>
      RestaurantTable.fromJson(await _replace('tables', table.toJson()));

  @override
  Future<List<Order>> fetchOrders() async =>
      (await _resource('orders')).map(Order.fromJson).toList();

  @override
  Future<Order> createOrder(Order order) async {
    final rows = await _resource('orders');
    final nextId =
        rows.fold<int>(0, (m, r) {
          final id = int.tryParse(r['id'].toString()) ?? 0;
          return id > m ? id : m;
        }) +
        1;
    final json = order.toJson()
      ..['id'] = nextId.toString()
      ..['_shifted'] = true;
    rows.insert(0, json);
    return Order.fromJson(json);
  }

  @override
  Future<Order> updateOrder(Order order) async =>
      Order.fromJson(await _replace('orders', order.toJson()));

  @override
  Future<void> deleteOrder(int orderId) async {
    final rows = await _resource('orders');
    rows.removeWhere((r) => r['id'].toString() == orderId.toString());
  }

  @override
  Future<List<Review>> fetchReviews() async =>
      (await _resource('reviews')).map(Review.fromJson).toList();

  @override
  Future<Review> updateReview(Review review) async =>
      Review.fromJson(await _replace('reviews', review.toJson()));

  @override
  Future<List<MenuItem>> fetchMenu() async =>
      (await _resource('menu')).map(MenuItem.fromJson).toList();
}
