import 'json_utils.dart';

/// Bir müşterinin restoran hakkındaki yorumunu temsil eden model sınıfı.
class Review {
  final int id;
  final String customerName;
  final int rating; // 1-5 arası puan
  final String comment;
  final DateTime date;
  final String? reply; // İşletmenin yanıtı (opsiyonel)

  const Review({
    required this.id,
    required this.customerName,
    required this.rating,
    required this.comment,
    required this.date,
    this.reply,
  });

  bool get isReplied => reply != null && reply!.isNotEmpty;

  Review copyWith({String? reply, DateTime? date}) => Review(
    id: id,
    customerName: customerName,
    rating: rating,
    comment: comment,
    date: date ?? this.date,
    reply: reply ?? this.reply,
  );

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: jsonInt(json['id']),
    customerName: json['customerName'] as String? ?? 'Misafir',
    rating: jsonInt(json['rating']).clamp(1, 5),
    comment: json['comment'] as String? ?? '',
    date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
    reply: json['reply'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id.toString(),
    'customerName': customerName,
    'rating': rating,
    'comment': comment,
    'date': date.toIso8601String(),
    'reply': reply,
  };
}
