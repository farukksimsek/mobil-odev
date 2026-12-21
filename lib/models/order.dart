/// Siparişin mutfaktaki/servisteki durumu.
enum OrderStatus { pending, preparing, served, paid, cancelled }

extension OrderStatusX on OrderStatus {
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
        name: json['name'] as String,
        quantity: json['quantity'] as int,
        unitPrice: (json['unitPrice'] as num).toDouble(),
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

  double get totalPrice => items.fold(0, (sum, item) => sum + item.total);

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  Order copyWith({OrderStatus? status}) {
    return Order(
      id: id,
      tableNumber: tableNumber,
      items: items,
      createdAt: createdAt,
      status: status ?? this.status,
      note: note,
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as int,
        tableNumber: json['tableNumber'] as int,
        items: (json['items'] as List)
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        status: OrderStatus.values.byName(json['status'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        note: json['note'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'tableNumber': tableNumber,
        'items': items.map((e) => e.toJson()).toList(),
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'note': note,
      };
}
