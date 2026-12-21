import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:restfood/app.dart';
import 'package:restfood/models/order.dart';

void main() {
  testWidgets('Uygulama Panel ekranıyla açılır', (tester) async {
    await tester.pumpWidget(const RestFoodApp());
    expect(find.text('Anlık Doluluk'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Alt menü ile sekmeler arasında geçiş yapılır', (tester) async {
    await tester.pumpWidget(const RestFoodApp());

    await tester.tap(find.text('Masalar'));
    await tester.pumpAndSettle();
    expect(find.text('Masalar / Doluluk'), findsOneWidget);

    await tester.tap(find.text('Siparişler').last);
    await tester.pumpAndSettle();
    expect(find.text('Sipariş no, masa veya ürün ara'), findsOneWidget);

    await tester.tap(find.text('Yorumlar'));
    await tester.pumpAndSettle();
    expect(find.text('Müşteri Yorumları'), findsOneWidget);
  });

  testWidgets('Siparişe dokununca detay ekranı açılır ve geri dönülür',
      (tester) async {
    await tester.pumpWidget(const RestFoodApp());
    await tester.tap(find.text('Sipariş #1024'));
    await tester.pumpAndSettle();
    expect(find.text('Ürünler'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Anlık Doluluk'), findsOneWidget);
  });

  testWidgets('Sipariş formu ürün seçilmeden kaydedilmez', (tester) async {
    await tester.pumpWidget(const RestFoodApp());
    await tester.tap(find.text('Yeni Sipariş'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Siparişi Kaydet'));
    await tester.pump();
    expect(find.text('En az bir ürün seçmelisiniz.'), findsOneWidget);
  });

  test('Order JSON dönüşümü ve toplam tutar', () {
    final order = Order.fromJson({
      'id': 1,
      'tableNumber': 4,
      'status': 'pending',
      'createdAt': '2026-12-21T12:00:00.000',
      'items': [
        {'name': 'Ayran', 'quantity': 2, 'unitPrice': 40},
        {'name': 'Künefe', 'quantity': 1, 'unitPrice': 160},
      ],
    });
    expect(order.totalPrice, 240);
    expect(order.itemCount, 3);
    expect(order.toJson()['status'], 'pending');
  });
}
