/// Restorandaki bir masanın durumu.
enum TableStatus { empty, occupied, reserved }

extension TableStatusX on TableStatus {
  String get label {
    switch (this) {
      case TableStatus.empty:
        return 'Boş';
      case TableStatus.occupied:
        return 'Dolu';
      case TableStatus.reserved:
        return 'Rezerve';
    }
  }
}

/// Restorandaki bir masayı temsil eden model sınıfı.
/// Aşama 2'de REST API'den gelen JSON verisi bu sınıfa dönüştürülecek.
class RestaurantTable {
  final int id;
  final int number;
  final int capacity;
  final TableStatus status;
  final int guestCount;

  const RestaurantTable({
    required this.id,
    required this.number,
    required this.capacity,
    this.status = TableStatus.empty,
    this.guestCount = 0,
  });

  RestaurantTable copyWith({TableStatus? status, int? guestCount}) {
    return RestaurantTable(
      id: id,
      number: number,
      capacity: capacity,
      status: status ?? this.status,
      guestCount: guestCount ?? this.guestCount,
    );
  }

  factory RestaurantTable.fromJson(Map<String, dynamic> json) {
    return RestaurantTable(
      id: json['id'] as int,
      number: json['number'] as int,
      capacity: json['capacity'] as int,
      status: TableStatus.values.byName(json['status'] as String),
      guestCount: json['guestCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'capacity': capacity,
        'status': status.name,
        'guestCount': guestCount,
      };
}
