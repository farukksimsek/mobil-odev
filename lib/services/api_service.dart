import '../data/mock_data.dart';
import '../models/order.dart';
import '../models/restaurant_table.dart';
import '../models/review.dart';

/// REST API ile iletişimden sorumlu servis sınıfı.
///
/// Aşama 1'de gerçek bağlantı yoktur; metotlar örnek verileri kısa bir
/// gecikmeyle döndürür. Aşama 2'de `http` paketi ile aşağıdaki uç noktalara
/// istek atılacak ve gelen JSON `fromJson` metotlarıyla modele dönüştürülecek:
///
///   GET    {baseUrl}/tables
///   PUT    {baseUrl}/tables/:id
///   GET    {baseUrl}/orders
///   POST   {baseUrl}/orders
///   PUT    {baseUrl}/orders/:id
///   DELETE {baseUrl}/orders/:id
///   GET    {baseUrl}/reviews
///   PUT    {baseUrl}/reviews/:id
class ApiService {
  /// MockAPI.io projesi oluşturulunca adres buraya yazılacak.
  /// (API anahtarı gerekirse .env dosyasında tutulacak, depoya eklenmeyecek.)
  static const String baseUrl = 'https://<proje-id>.mockapi.io/api/v1';

  Future<List<RestaurantTable>> fetchTables() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.tables();
  }

  Future<List<Order>> fetchOrders() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.orders();
  }

  Future<List<Review>> fetchReviews() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.reviews();
  }
}
