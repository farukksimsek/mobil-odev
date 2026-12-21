/// Menüdeki bir ürün. Sipariş ekleme formunda seçim listesi olarak kullanılır.
class MenuItem {
  final String name;
  final String category;
  final double price;

  const MenuItem({
    required this.name,
    required this.category,
    required this.price,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        name: json['name'] as String,
        category: json['category'] as String,
        price: (json['price'] as num).toDouble(),
      );
}
