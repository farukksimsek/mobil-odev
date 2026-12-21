import 'package:flutter/foundation.dart';

import '../data/mock_data.dart';
import '../models/order.dart';
import '../models/restaurant_table.dart';
import '../models/review.dart';

/// Uygulamanın ortak verisini (masalar, siparişler, yorumlar) tutan sınıf.
///
/// Aşama 1'de örnek verilerle çalışır ve ekranlar ListenableBuilder ile
/// değişiklikleri dinler. Aşama 2'de bu sınıf `provider` paketi ile
/// (ChangeNotifierProvider) uygulamaya verilecek ve veriler ApiService'ten
/// yüklenecek.
class RestaurantStore extends ChangeNotifier {
  RestaurantStore._();

  /// Aşama 1 için basit tekil (singleton) örnek.
  static final RestaurantStore instance = RestaurantStore._();

  final List<RestaurantTable> _tables = MockData.tables();
  final List<Order> _orders = MockData.orders();
  final List<Review> _reviews = MockData.reviews();

  List<RestaurantTable> get tables => List.unmodifiable(_tables);
  List<Order> get orders => List.unmodifiable(_orders);
  List<Review> get reviews => List.unmodifiable(_reviews);

  // ---------- Doluluk ----------
  int get totalCapacity => _tables.fold(0, (s, t) => s + t.capacity);
  int get currentGuests => _tables.fold(0, (s, t) => s + t.guestCount);
  int get occupiedTableCount =>
      _tables.where((t) => t.status == TableStatus.occupied).length;
  int get emptyTableCount =>
      _tables.where((t) => t.status == TableStatus.empty).length;
  int get reservedTableCount =>
      _tables.where((t) => t.status == TableStatus.reserved).length;

  /// Kişi kapasitesine göre doluluk oranı (0.0 - 1.0).
  double get occupancyRate =>
      totalCapacity == 0 ? 0 : currentGuests / totalCapacity;

  void updateTable(int tableId, TableStatus status, {int guestCount = 0}) {
    final index = _tables.indexWhere((t) => t.id == tableId);
    if (index == -1) return;
    _tables[index] = _tables[index].copyWith(
      status: status,
      guestCount: status == TableStatus.occupied ? guestCount : 0,
    );
    notifyListeners();
  }

  // ---------- Siparişler ----------
  int get activeOrderCount => _orders
      .where((o) =>
          o.status == OrderStatus.pending || o.status == OrderStatus.preparing)
      .length;

  double get todayRevenue => _orders
      .where((o) => o.status != OrderStatus.cancelled)
      .fold(0, (s, o) => s + o.totalPrice);

  int get nextOrderId =>
      _orders.isEmpty ? 1 : _orders.map((o) => o.id).reduce((a, b) => a > b ? a : b) + 1;

  void addOrder(Order order) {
    _orders.insert(0, order);
    notifyListeners();
  }

  void updateOrderStatus(int orderId, OrderStatus status) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;
    _orders[index] = _orders[index].copyWith(status: status);
    notifyListeners();
  }

  void deleteOrder(int orderId) {
    _orders.removeWhere((o) => o.id == orderId);
    notifyListeners();
  }

  Order? orderById(int id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  // ---------- Yorumlar ----------
  double get averageRating => _reviews.isEmpty
      ? 0
      : _reviews.fold(0, (s, r) => s + r.rating) / _reviews.length;

  void replyToReview(int reviewId, String reply) {
    final index = _reviews.indexWhere((r) => r.id == reviewId);
    if (index == -1) return;
    _reviews[index] = _reviews[index].copyWith(reply: reply);
    notifyListeners();
  }

  Review? reviewById(int id) {
    for (final r in _reviews) {
      if (r.id == id) return r;
    }
    return null;
  }
}
