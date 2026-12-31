import 'json_utils.dart';

/// Siparişin mutfaktaki/servisteki durumu.
enum OrderStatus { pending, preparing, served, paid, cancelled }

extension OrderStatusX on OrderStatus {
  /// Ekranda gösterilecek Türkçe ad.
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Bekliyor';
      case OrderStatus.preparing:
        return 'Hazırlanıyor';
      case OrderStatus.served:
        return 'Servis Edildi';
      case OrderStatus.paid:
        return 'Ödendi';
      case OrderStatus.cancelled:
        return 'İptal';
    }
  }
}

/// Bir siparişteki tek bir ürün satırı.
class OrderItem {
  final String name;
  final int quantity;
  final double unitPrice;

  const OrderItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  double get total => quantity * unitPrice;

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    name: json['name'] as String? ?? '',
    quantity: jsonInt(json['quantity'], fallback: 1),
    unitPrice: jsonDouble(json['unitPrice']),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'quantity': quantity,
    'unitPrice': unitPrice,
  };
}

/// Restorana gelen bir siparişi temsil eden model sınıfı.
class Order {
  final int id;
  final int tableNumber;
  final List<OrderItem> items;
  final OrderStatus status;
  final DateTime createdAt;
  final String note;

  const Order({
    required this.id,
    required this.tableNumber,
    required this.items,
    required this.createdAt,
    this.status = OrderStatus.pending,
    this.note = '',
  });

  /// Toplam tutar saklanmaz, ürünlerden her seferinde hesaplanır.
  double get totalPrice => items.fold(0, (sum, item) => sum + item.total);

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  Order copyWith({OrderStatus? status, int? id, DateTime? createdAt}) {
    return Order(
      id: id ?? this.id,
      tableNumber: tableNumber,
      items: items,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      note: note,
    );
  }

  /// API'den gelen JSON nesnesini modele çevirir.
  /// Örnek: {"id": "1024", "tableNumber": 3, "status": "pending", ...}
  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: jsonInt(json['id']),
    tableNumber: jsonInt(json['tableNumber']),
    items: [
      for (final e in (json['items'] as List? ?? const []))
        OrderItem.fromJson(e as Map<String, dynamic>),
    ],
    status:
        OrderStatus.values.asNameMap()[json['status']] ?? OrderStatus.pending,
    createdAt:
        DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
        DateTime.now(),
    note: json['note'] as String? ?? '',
  );

  /// Modeli API'ye gönderilecek JSON nesnesine çevirir.
  Map<String, dynamic> toJson() => {
    'id': id.toString(),
    'tableNumber': tableNumber,
    'items': [for (final i in items) i.toJson()],
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'note': note,
  };
}
