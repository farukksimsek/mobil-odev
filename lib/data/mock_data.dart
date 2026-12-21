import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/restaurant_table.dart';
import '../models/review.dart';

/// Aşama 1 için geçici örnek veriler.
/// Aşama 2'de bu veriler REST API'den (ApiService) gelecek,
/// Aşama 3'te ise yerel veritabanına (SQLite) kaydedilecek.
class MockData {
  MockData._();

  static const String restaurantName = 'RESTFOOD Kadıköy';

  static List<RestaurantTable> tables() => const [
        RestaurantTable(id: 1, number: 1, capacity: 2, status: TableStatus.occupied, guestCount: 2),
        RestaurantTable(id: 2, number: 2, capacity: 4, status: TableStatus.empty),
        RestaurantTable(id: 3, number: 3, capacity: 4, status: TableStatus.occupied, guestCount: 3),
        RestaurantTable(id: 4, number: 4, capacity: 6, status: TableStatus.reserved),
        RestaurantTable(id: 5, number: 5, capacity: 2, status: TableStatus.occupied, guestCount: 2),
        RestaurantTable(id: 6, number: 6, capacity: 4, status: TableStatus.empty),
        RestaurantTable(id: 7, number: 7, capacity: 8, status: TableStatus.occupied, guestCount: 7),
        RestaurantTable(id: 8, number: 8, capacity: 4, status: TableStatus.empty),
        RestaurantTable(id: 9, number: 9, capacity: 2, status: TableStatus.reserved),
        RestaurantTable(id: 10, number: 10, capacity: 4, status: TableStatus.occupied, guestCount: 4),
        RestaurantTable(id: 11, number: 11, capacity: 6, status: TableStatus.empty),
        RestaurantTable(id: 12, number: 12, capacity: 4, status: TableStatus.occupied, guestCount: 2),
      ];

  static const List<MenuItem> menu = [
    MenuItem(name: 'Adana Kebap', category: 'Ana Yemek', price: 320),
    MenuItem(name: 'Izgara Köfte', category: 'Ana Yemek', price: 280),
    MenuItem(name: 'Tavuk Şiş', category: 'Ana Yemek', price: 250),
    MenuItem(name: 'Mercimek Çorbası', category: 'Çorba', price: 90),
    MenuItem(name: 'Çoban Salata', category: 'Salata', price: 110),
    MenuItem(name: 'Künefe', category: 'Tatlı', price: 160),
    MenuItem(name: 'Ayran', category: 'İçecek', price: 40),
    MenuItem(name: 'Türk Kahvesi', category: 'İçecek', price: 70),
  ];

  static List<Order> orders() {
    final now = DateTime.now();
    return [
      Order(
        id: 1024,
        tableNumber: 3,
        createdAt: now.subtract(const Duration(minutes: 5)),
        status: OrderStatus.pending,
        items: const [
          OrderItem(name: 'Adana Kebap', quantity: 2, unitPrice: 320),
          OrderItem(name: 'Ayran', quantity: 2, unitPrice: 40),
        ],
        note: 'Biri acısız olsun.',
      ),
      Order(
        id: 1023,
        tableNumber: 7,
        createdAt: now.subtract(const Duration(minutes: 14)),
        status: OrderStatus.preparing,
        items: const [
          OrderItem(name: 'Izgara Köfte', quantity: 3, unitPrice: 280),
          OrderItem(name: 'Çoban Salata', quantity: 2, unitPrice: 110),
          OrderItem(name: 'Mercimek Çorbası', quantity: 4, unitPrice: 90),
        ],
      ),
      Order(
        id: 1022,
        tableNumber: 1,
        createdAt: now.subtract(const Duration(minutes: 27)),
        status: OrderStatus.served,
        items: const [
          OrderItem(name: 'Tavuk Şiş', quantity: 1, unitPrice: 250),
          OrderItem(name: 'Türk Kahvesi', quantity: 2, unitPrice: 70),
        ],
      ),
      Order(
        id: 1021,
        tableNumber: 10,
        createdAt: now.subtract(const Duration(minutes: 41)),
        status: OrderStatus.served,
        items: const [
          OrderItem(name: 'Adana Kebap', quantity: 4, unitPrice: 320),
          OrderItem(name: 'Künefe', quantity: 2, unitPrice: 160),
        ],
      ),
      Order(
        id: 1020,
        tableNumber: 5,
        createdAt: now.subtract(const Duration(hours: 1, minutes: 10)),
        status: OrderStatus.paid,
        items: const [
          OrderItem(name: 'Izgara Köfte', quantity: 2, unitPrice: 280),
        ],
      ),
      Order(
        id: 1019,
        tableNumber: 12,
        createdAt: now.subtract(const Duration(hours: 2)),
        status: OrderStatus.cancelled,
        items: const [
          OrderItem(name: 'Künefe', quantity: 1, unitPrice: 160),
        ],
        note: 'Müşteri vazgeçti.',
      ),
    ];
  }

  static List<Review> reviews() {
    final now = DateTime.now();
    return [
      Review(
        id: 1,
        customerName: 'Elif Y.',
        rating: 5,
        comment: 'Kebaplar harikaydı, servis çok hızlıydı. Kesinlikle tekrar geleceğiz!',
        date: now.subtract(const Duration(hours: 3)),
      ),
      Review(
        id: 2,
        customerName: 'Mehmet K.',
        rating: 4,
        comment: 'Lezzet güzel ama akşam saatlerinde biraz kalabalıktı, masa için bekledik.',
        date: now.subtract(const Duration(days: 1)),
        reply: 'Geri bildiriminiz için teşekkürler, rezervasyon sistemimizi geliştiriyoruz.',
      ),
      Review(
        id: 3,
        customerName: 'Zeynep A.',
        rating: 3,
        comment: 'Yemekler ortalamaydı, tatlı porsiyonu küçüktü.',
        date: now.subtract(const Duration(days: 2)),
      ),
      Review(
        id: 4,
        customerName: 'Can D.',
        rating: 5,
        comment: 'Künefe şimdiye kadar yediğim en iyisiydi.',
        date: now.subtract(const Duration(days: 3)),
      ),
      Review(
        id: 5,
        customerName: 'Ayşe T.',
        rating: 2,
        comment: 'Siparişimiz 40 dakika gecikti, garsonlar ilgisizdi.',
        date: now.subtract(const Duration(days: 4)),
      ),
      Review(
        id: 6,
        customerName: 'Burak S.',
        rating: 4,
        comment: 'Fiyat/performans olarak gayet iyi, ortam temiz.',
        date: now.subtract(const Duration(days: 6)),
      ),
    ];
  }

  /// İstatistik ekranı için son 7 günün sipariş sayıları (Pzt-Paz).
  static const List<int> weeklyOrderCounts = [42, 38, 51, 47, 63, 88, 74];

  /// Saatlik ortalama doluluk oranları (%) 12:00 - 23:00.
  static const List<int> hourlyOccupancy = [
    35, 72, 80, 55, 30, 25, 40, 68, 92, 95, 70, 45,
  ];
}
