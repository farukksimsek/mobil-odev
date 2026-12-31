import 'package:restfood/models/menu_item.dart';
import 'package:restfood/models/order.dart';
import 'package:restfood/models/restaurant_table.dart';
import 'package:restfood/models/review.dart';
import 'package:restfood/services/restaurant_api.dart';

/// Testlerde kullanılan sahte API: ağ yok, gecikme yok, veriler bellekte.
/// [fail] true yapılırsa her istek [ApiException] fırlatır.
class FakeApi implements RestaurantApi {
  bool fail = false;

  final tables = <RestaurantTable>[
    const RestaurantTable(
      id: 1,
      number: 1,
      capacity: 4,
      status: TableStatus.occupied,
      guestCount: 2,
    ),
    const RestaurantTable(id: 2, number: 2, capacity: 4),
  ];
  final orders = <Order>[
    Order(
      id: 1024,
      tableNumber: 3,
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      items: const [
        OrderItem(name: 'Adana Kebap', quantity: 2, unitPrice: 320),
      ],
    ),
  ];
  final reviews = <Review>[
    Review(
      id: 1,
      customerName: 'Elif Y.',
      rating: 5,
      comment: 'Harika!',
      date: DateTime.now(),
    ),
  ];
  final menu = const [
    MenuItem(name: 'Adana Kebap', category: 'Ana Yemek', price: 320),
    MenuItem(name: 'Ayran', category: 'İçecek', price: 40),
  ];

  void _check() {
    if (fail) throw const ApiException('Sunucuya bağlanılamadı.');
  }

  @override
  Future<List<RestaurantTable>> fetchTables() async {
    _check();
    return [...tables];
  }

  @override
  Future<List<Order>> fetchOrders() async {
    _check();
    return [...orders];
  }

  @override
  Future<List<Review>> fetchReviews() async {
    _check();
    return [...reviews];
  }

  @override
  Future<List<MenuItem>> fetchMenu() async {
    _check();
    return [...menu];
  }

  @override
  Future<RestaurantTable> updateTable(RestaurantTable table) async {
    _check();
    return table;
  }

  @override
  Future<Order> createOrder(Order order) async {
    _check();
    final created = order.copyWith(id: 2000 + orders.length);
    orders.insert(0, created);
    return created;
  }

  @override
  Future<Order> updateOrder(Order order) async {
    _check();
    return order;
  }

  @override
  Future<void> deleteOrder(int orderId) async {
    _check();
    orders.removeWhere((o) => o.id == orderId);
  }

  @override
  Future<Review> updateReview(Review review) async {
    _check();
    return review;
  }
}
