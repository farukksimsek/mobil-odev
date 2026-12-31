import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/restaurant_table.dart';
import '../models/review.dart';

/// API isteği başarısız olduğunda fırlatılan hata.
/// [message] kullanıcıya gösterilecek anlaşılır Türkçe metindir.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Uygulamanın kullandığı REST uç noktaları.
///
///   GET    /tables          PUT /tables/:id
///   GET    /orders          POST /orders   PUT /orders/:id   DELETE /orders/:id
///   GET    /reviews         PUT /reviews/:id
///   GET    /menu
///
/// Bu sınıf bir "sözleşme"dir (abstract class). İki gerçekleştirmesi vardır:
///  * [HttpRestaurantApi]: `http` paketiyle gerçek sunucuya istek atar.
///  * [LocalJsonApi]: assets içindeki JSON dosyalarını sahte sunucu gibi kullanır.
/// Testlerde de sahte bir sürüm verilebilir.
abstract class RestaurantApi {
  Future<List<RestaurantTable>> fetchTables();
  Future<RestaurantTable> updateTable(RestaurantTable table);

  Future<List<Order>> fetchOrders();
  Future<Order> createOrder(Order order);
  Future<Order> updateOrder(Order order);
  Future<void> deleteOrder(int orderId);

  Future<List<Review>> fetchReviews();
  Future<Review> updateReview(Review review);

  Future<List<MenuItem>> fetchMenu();
}
