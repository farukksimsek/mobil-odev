import 'package:flutter/foundation.dart';

import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/restaurant_table.dart';
import '../models/review.dart';
import '../services/restaurant_api.dart';

/// Verilerin yüklenme durumu. Ekranlar buna göre yükleniyor / hata / içerik
/// görünümlerinden birini gösterir.
enum LoadStatus { initial, loading, loaded, error }

/// Uygulamanın ortak verisini (masalar, siparişler, yorumlar, menü) tutan sınıf.
///
/// `provider` paketiyle `ChangeNotifierProvider` olarak uygulamanın en üstüne
/// verilir. Ekranlar `context.watch<RestaurantStore>()` ile dinler; veri
/// değişince [notifyListeners] çağrılır ve dinleyen bütün ekranlar yeniden
/// çizilir. Veriler [RestaurantApi] üzerinden REST API'den gelir.
class RestaurantStore extends ChangeNotifier {
  RestaurantStore(this._api);

  final RestaurantApi _api;

  LoadStatus _status = LoadStatus.initial;
  String? _errorMessage;

  List<RestaurantTable> _tables = [];
  List<Order> _orders = [];
  List<Review> _reviews = [];
  List<MenuItem> _menu = [];

  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == LoadStatus.loading;

  List<RestaurantTable> get tables => List.unmodifiable(_tables);
  List<Order> get orders => List.unmodifiable(_orders);
  List<Review> get reviews => List.unmodifiable(_reviews);
  List<MenuItem> get menu => List.unmodifiable(_menu);

  /// Bütün verileri API'den yükler. Hata olursa [errorMessage] dolar ve
  /// ekranlar "Tekrar dene" düğmesi gösterir.
  Future<void> loadAll() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      // Dört istek aynı anda gönderilir, hepsi bitince devam edilir.
      final results = await Future.wait([
        _api.fetchTables(),
        _api.fetchOrders(),
        _api.fetchReviews(),
        _api.fetchMenu(),
      ]);
      _tables = (results[0] as List<RestaurantTable>)
        ..sort((a, b) => a.number.compareTo(b.number));
      _orders = (results[1] as List<Order>)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _reviews = results[2] as List<Review>;
      _menu = results[3] as List<MenuItem>;
      _status = LoadStatus.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LoadStatus.error;
    } catch (_) {
      _errorMessage = 'Beklenmeyen bir hata oluştu.';
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------- Masalar
  int get totalCapacity => _tables.fold(0, (s, t) => s + t.capacity);
  int get currentGuests => _tables.fold(0, (s, t) => s + t.guestCount);

  int countTables(TableStatus status) =>
      _tables.where((t) => t.status == status).length;

  /// Kişi kapasitesine göre doluluk oranı (0.0 - 1.0).
  double get occupancyRate =>
      totalCapacity == 0 ? 0 : currentGuests / totalCapacity;

  /// Masa durumunu API'ye gönderir (PUT), başarılı olursa listede günceller.
  /// Hata olursa [ApiException] ekrana iletilir.
  Future<void> updateTable(
    int tableId,
    TableStatus status,
    int guestCount,
  ) async {
    final i = _tables.indexWhere((t) => t.id == tableId);
    if (i == -1) return;
    final changed = _tables[i].copyWith(
      status: status,
      guestCount: status == TableStatus.occupied ? guestCount : 0,
    );
    final saved = await _api.updateTable(changed);
    _tables[i] = saved;
    notifyListeners();
  }

  // ------------------------------------------------------------- Siparişler
  int get activeOrderCount => _orders
      .where(
        (o) =>
            o.status == OrderStatus.pending ||
            o.status == OrderStatus.preparing,
      )
      .length;

  double get todayRevenue => _orders
      .where((o) => o.status != OrderStatus.cancelled)
      .fold(0, (s, o) => s + o.totalPrice);

  Order? orderById(int id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Yeni siparişi API'ye gönderir (POST). Sunucunun verdiği id ile döner.
  Future<Order> addOrder(Order order) async {
    final created = await _api.createOrder(order);
    _orders.insert(0, created);
    notifyListeners();
    return created;
  }

  Future<void> updateOrderStatus(int orderId, OrderStatus status) async {
    final current = orderById(orderId);
    if (current == null) return;
    final saved = await _api.updateOrder(current.copyWith(status: status));
    final i = _orders.indexWhere((o) => o.id == orderId);
    if (i != -1) _orders[i] = saved;
    notifyListeners();
  }

  Future<void> deleteOrder(int orderId) async {
    await _api.deleteOrder(orderId);
    _orders.removeWhere((o) => o.id == orderId);
    notifyListeners();
  }

  // --------------------------------------------------------------- Yorumlar
  double get averageRating => _reviews.isEmpty
      ? 0
      : _reviews.fold(0, (s, r) => s + r.rating) / _reviews.length;

  Review? reviewById(int id) {
    for (final r in _reviews) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<void> replyToReview(int reviewId, String reply) async {
    final current = reviewById(reviewId);
    if (current == null) return;
    final saved = await _api.updateReview(current.copyWith(reply: reply));
    final i = _reviews.indexWhere((r) => r.id == reviewId);
    if (i != -1) _reviews[i] = saved;
    notifyListeners();
  }
}
