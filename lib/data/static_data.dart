/// API'den gelmeyen sabit bilgiler.
///
/// Aşama 2'de masalar, siparişler, yorumlar ve menü REST API'den gelir
/// (bkz. `lib/services/`). Haftalık ve saatlik istatistikler için henüz bir
/// uç nokta olmadığından örnek değerler burada tutulur.
class StaticData {
  StaticData._();

  static const String restaurantName = 'RESTFOOD Kadıköy';

  /// Son 7 günün sipariş sayıları (Pzt-Paz).
  static const List<int> weeklyOrderCounts = [42, 38, 51, 47, 63, 88, 74];

  /// Saatlik ortalama doluluk oranları (%) 12:00 - 23:00.
  static const List<int> hourlyOccupancy = [
    35,
    72,
    80,
    55,
    30,
    25,
    40,
    68,
    92,
    95,
    70,
    45,
  ];
}
