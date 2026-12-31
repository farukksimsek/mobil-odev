import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/restaurant_table.dart';
import '../models/review.dart';
import 'restaurant_api.dart';

/// `http` paketi ile gerçek REST API'ye (ör. MockAPI.io) istek atan servis.
///
/// Her istekte:
///  1. Uri oluşturulur, istek gönderilir (zaman aşımı: [ApiConfig.timeout]).
///  2. Durum kodu 200-299 değilse [ApiException] fırlatılır.
///  3. Gövde `jsonDecode` ile çözülür ve `fromJson` ile modele çevrilir.
class HttpRestaurantApi implements RestaurantApi {
  final String baseUrl;
  final http.Client _client;

  /// [client] testlerde sahte istemci (MockClient) vermek için kullanılır.
  HttpRestaurantApi(this.baseUrl, {http.Client? client})
    : _client = client ?? http.Client();

  static const _headers = {'Content-Type': 'application/json'};

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  /// Bütün isteklerin geçtiği ortak metot: hata yönetimi burada yapılır.
  Future<dynamic> _send(
    Future<http.Response> Function() request, {
    required String action,
  }) async {
    final http.Response res;
    try {
      res = await request().timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw ApiException('$action: sunucu zamanında yanıt vermedi.');
    } on http.ClientException {
      throw ApiException(
        '$action: sunucuya bağlanılamadı. İnternet bağlantınızı kontrol edin.',
      );
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        '$action başarısız oldu (hata kodu ${res.statusCode}).',
        statusCode: res.statusCode,
      );
    }
    if (res.body.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw ApiException('$action: sunucudan gelen veri okunamadı.');
    }
  }

  Future<List<Map<String, dynamic>>> _getList(
    String path,
    String action,
  ) async {
    final data = await _send(() => _client.get(_uri(path)), action: action);
    if (data is! List) {
      throw ApiException('$action: beklenmeyen veri biçimi.');
    }
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> _put(
    String path,
    Map<String, dynamic> body,
    String action,
  ) async {
    final data = await _send(
      () => _client.put(_uri(path), headers: _headers, body: jsonEncode(body)),
      action: action,
    );
    return data as Map<String, dynamic>;
  }

  // ------------------------------------------------------------- Masalar
  @override
  Future<List<RestaurantTable>> fetchTables() async => (await _getList(
    '/tables',
    'Masalar alınamadı',
  )).map(RestaurantTable.fromJson).toList();

  @override
  Future<RestaurantTable> updateTable(RestaurantTable table) async =>
      RestaurantTable.fromJson(
        await _put(
          '/tables/${table.id}',
          table.toJson(),
          'Masa güncellenemedi',
        ),
      );

  // ----------------------------------------------------------- Siparişler
  @override
  Future<List<Order>> fetchOrders() async => (await _getList(
    '/orders',
    'Siparişler alınamadı',
  )).map(Order.fromJson).toList();

  @override
  Future<Order> createOrder(Order order) async {
    // Yeni kaydın id'sini sunucu verir; bu yüzden id gönderilmez.
    final body = order.toJson()..remove('id');
    final data = await _send(
      () => _client.post(
        _uri('/orders'),
        headers: _headers,
        body: jsonEncode(body),
      ),
      action: 'Sipariş kaydedilemedi',
    );
    return Order.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<Order> updateOrder(Order order) async => Order.fromJson(
    await _put('/orders/${order.id}', order.toJson(), 'Sipariş güncellenemedi'),
  );

  @override
  Future<void> deleteOrder(int orderId) async {
    await _send(
      () => _client.delete(_uri('/orders/$orderId')),
      action: 'Sipariş silinemedi',
    );
  }

  // ------------------------------------------------------------- Yorumlar
  @override
  Future<List<Review>> fetchReviews() async => (await _getList(
    '/reviews',
    'Yorumlar alınamadı',
  )).map(Review.fromJson).toList();

  @override
  Future<Review> updateReview(Review review) async => Review.fromJson(
    await _put('/reviews/${review.id}', review.toJson(), 'Yanıt kaydedilemedi'),
  );

  // ----------------------------------------------------------------- Menü
  @override
  Future<List<MenuItem>> fetchMenu() async => (await _getList(
    '/menu',
    'Menü alınamadı',
  )).map(MenuItem.fromJson).toList();
}
