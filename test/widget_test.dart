import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:restfood/app.dart';

import 'fake_api.dart';

/// Arayüz testleri: veriler sahte API'den gelir (ağ kullanılmaz).
void main() {
  testWidgets('Veriler yüklenince Panel açılır', (tester) async {
    await tester.pumpWidget(RestFoodRoot(api: FakeApi()));
    await tester.pumpAndSettle();
    expect(find.text('Anlık Doluluk'), findsOneWidget);
    expect(find.text('Sipariş #1024'), findsOneWidget);
  });

  testWidgets('API hata verirse "Tekrar dene" gösterilir ve tekrar yüklenir', (
    tester,
  ) async {
    final api = FakeApi()..fail = true;
    await tester.pumpWidget(RestFoodRoot(api: api));
    await tester.pumpAndSettle();
    expect(find.text('Tekrar dene'), findsOneWidget);

    api.fail = false;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Anlık Doluluk'), findsOneWidget);
  });

  testWidgets('Alt menü ile sekmeler arasında geçiş yapılır', (tester) async {
    await tester.pumpWidget(RestFoodRoot(api: FakeApi()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Masalar'));
    await tester.pumpAndSettle();
    expect(find.text('Masalar / Doluluk'), findsOneWidget);

    await tester.tap(find.text('Yorumlar'));
    await tester.pumpAndSettle();
    expect(find.text('Müşteri Yorumları'), findsOneWidget);
  });

  testWidgets('Siparişe dokununca detay açılır, geri ile dönülür', (
    tester,
  ) async {
    await tester.pumpWidget(RestFoodRoot(api: FakeApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sipariş #1024'));
    await tester.pumpAndSettle();
    expect(find.text('Ürünler'), findsOneWidget);
    expect(find.text('Masa 3'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Anlık Doluluk'), findsOneWidget);
  });

  testWidgets('Sipariş formu ürün seçilmeden kaydedilmez', (tester) async {
    await tester.pumpWidget(RestFoodRoot(api: FakeApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yeni Sipariş'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Siparişi Kaydet'));
    await tester.pump();
    expect(find.text('En az bir ürün seçmelisiniz.'), findsOneWidget);
  });

  testWidgets('Ayarlardan karanlık tema açılır', (tester) async {
    await tester.pumpWidget(RestFoodRoot(api: FakeApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Karanlık tema'));
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
