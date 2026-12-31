/// JSON dönüşümlerinde ortak kullanılan küçük yardımcılar.
///
/// MockAPI.io gibi servisler `id` alanını metin ("12") olarak döndürür.
/// Bu yüzden sayı beklenen alanlar hem int hem String olarak kabul edilir.
int jsonInt(Object? value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double jsonDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
