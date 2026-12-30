import 'json_utils.dart';

/// Restorandaki bir masanın durumu.
enum TableStatus { empty, occupied, reserved }

extension TableStatusX on TableStatus {
  /// Ekranda gösterilecek Türkçe ad.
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
///
/// Alanlar `final` olduğu için nesne değiştirilemez; bir değeri değiştirmek
/// için [copyWith] ile yeni bir nesne oluşturulur.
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

  /// API'den gelen JSON nesnesini modele çevirir.
  factory RestaurantTable.fromJson(Map<String, dynamic> json) =>
      RestaurantTable(
        id: jsonInt(json['id']),
        number: jsonInt(json['number']),
        capacity: jsonInt(json['capacity']),
        status:
            TableStatus.values.asNameMap()[json['status']] ?? TableStatus.empty,
        guestCount: jsonInt(json['guestCount']),
      );

  /// Modeli API'ye gönderilecek JSON nesnesine çevirir.
  Map<String, dynamic> toJson() => {
    'id': id.toString(),
    'number': number,
    'capacity': capacity,
    'status': status.name,
    'guestCount': guestCount,
  };
}
