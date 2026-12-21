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

  Review copyWith({String? reply}) => Review(
        id: id,
        customerName: customerName,
        rating: rating,
        comment: comment,
        date: date,
        reply: reply ?? this.reply,
      );

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'] as int,
        customerName: json['customerName'] as String,
        rating: json['rating'] as int,
        comment: json['comment'] as String,
        date: DateTime.parse(json['date'] as String),
        reply: json['reply'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerName': customerName,
        'rating': rating,
        'comment': comment,
        'date': date.toIso8601String(),
        'reply': reply,
      };
}
