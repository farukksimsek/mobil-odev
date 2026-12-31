import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:restfood/models/order.dart';
import 'package:restfood/providers/restaurant_store.dart';
import 'package:restfood/services/http_restaurant_api.dart';
import 'package:restfood/services/restaurant_api.dart';

import 'fake_api.dart';

/// REST API, JSON dönüşümü ve Provider (store) testleri.
void main() {
  group('JSON dönüşümleri', () {
    test('Order.fromJson metin id ve iç içe ürünleri okur', () {
      final order = Order.fromJson({
        'id': '1024', // MockAPI id'yi metin olarak döndürür
        'tableNumber': 3,
        'status': 'preparing',
        'createdAt': '2026-12-21T14:00:00',
        'note': 'Acısız',
        'items': [
          {'name': 'Ayran', 'quantity': 2, 'unitPrice': 40},
        ],
      });
      expect(order.id, 1024);
      expect(order.status, OrderStatus.preparing);
      expect(order.totalPrice, 80);
    });

    test('toJson -> fromJson aynı siparişi verir', () {
      final order = Order(
        id: 7,
        tableNumber: 2,
        createdAt: DateTime(2026, 12, 21, 12),
        items: const [OrderItem(name: 'Künefe', quantity: 1, unitPrice: 160)],
        status: OrderStatus.paid,
      );
      final again = Order.fromJson(order.toJson());
      expect(again.id, 7);
      expect(again.status, OrderStatus.paid);
      expect(again.items.single.name, 'Künefe');
    });
  });

  group('HttpRestaurantApi', () {
    test('GET /orders yanıtını modele çevirir', () async {
      final client = MockClient((req) async {
        expect(req.url.toString(), 'https://ornek.api/orders');
        return http.Response(
          jsonEncode([
            {
              'id': '1',
              'tableNumber': 4,
              'status': 'pending',
              'createdAt': '2026-12-21T12:00:00',
              'items': [],
            },
          ]),
          200,
        );
      });
      final api = HttpRestaurantApi('https://ornek.api', client: client);
      final orders = await api.fetchOrders();
      expect(orders.single.tableNumber, 4);
    });

    test('Sunucu 500 döndürürse ApiException fırlatılır', () async {
      final client = MockClient((_) async => http.Response('hata', 500));
      final api = HttpRestaurantApi('https://ornek.api', client: client);
      expect(
        api.fetchTables(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test(
      'POST /orders gövdesinde id gönderilmez, sunucunun id si kullanılır',
      () async {
        final client = MockClient((req) async {
          expect(req.method, 'POST');
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          expect(body.containsKey('id'), isFalse);
          return http.Response(jsonEncode({...body, 'id': '99'}), 201);
        });
        final api = HttpRestaurantApi('https://ornek.api', client: client);
        final created = await api.createOrder(
          Order(
            id: 0,
            tableNumber: 1,
            createdAt: DateTime(2026, 12, 21),
            items: const [OrderItem(name: 'Ayran', quantity: 1, unitPrice: 40)],
          ),
        );
        expect(created.id, 99);
      },
    );
  });

  group('RestaurantStore (Provider)', () {
    test('loadAll başarılı olunca veriler yüklenir', () async {
      final store = RestaurantStore(FakeApi());
      await store.loadAll();
      expect(store.status, LoadStatus.loaded);
      expect(store.orders, hasLength(1));
      expect(store.occupancyRate, 0.25);
    });

    test('loadAll hata verirse durum error olur ve mesaj dolar', () async {
      final store = RestaurantStore(FakeApi()..fail = true);
      await store.loadAll();
      expect(store.status, LoadStatus.error);
      expect(store.errorMessage, isNotNull);
    });

    test(
      'addOrder sunucunun verdiği id ile listeye ekler ve dinleyicileri uyarır',
      () async {
        final store = RestaurantStore(FakeApi());
        await store.loadAll();
        var notified = 0;
        store.addListener(() => notified++);
        final created = await store.addOrder(
          Order(
            id: 0,
            tableNumber: 2,
            createdAt: DateTime.now(),
            items: const [OrderItem(name: 'Ayran', quantity: 1, unitPrice: 40)],
          ),
        );
        expect(created.id, isNot(0));
        expect(store.orders.first.id, created.id);
        expect(notified, 1);
      },
    );
  });
}
