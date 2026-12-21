# RESTFOOD – Aşamalara Göre Uygulama Durumu

Bu dosya, dönem projesinin hangi aşamasında hangi işlerin yapıldığını ve yapılacağını gösterir.
Aşama 1 maddeleri hocanın ödev metninden alınmıştır. Aşama 2-4 için plan, Aşama 1 metninde
"sonraki aşamalarda" yapılacağı belirtilen konulara (REST API, JSON, durum yönetimi, yerel veri,
testler) göre hazırlanmıştır; hoca yeni aşama metinlerini verdiğinde güncellenecektir.

---

## ✅ Aşama 1 – Kapsam, gereksinimler ve temel arayüz (tamamlandı)

| # | Ödev maddesi | Durum | Nerede? |
|---|---|---|---|
| 1 | Grup bilgileri (ad, üyeler, numaralar, GitHub hesapları) | ✅ | README.md, proje dokümanı Bölüm 1 |
| 2 | Proje konusu ve önerisi | ✅ | Proje dokümanı Bölüm 2 |
| 3 | Numaralandırılmış fonksiyonel gereksinimler (FG1–FG20) | ✅ | Proje dokümanı Bölüm 3 |
| 4 | Görev dağılımı | ✅ | Proje dokümanı Bölüm 4 |
| 5 | En az 5 ekran taslağı | ✅ (9 ekran) | Proje dokümanı Bölüm 5, `docs/screenshots/` |
| 6 | Gezinme diyagramı | ✅ | `docs/gezinme_diyagrami.png` |
| 7 | Flutter projesi, en az 5 ekranın temel arayüzü, ayrı Dart dosyaları | ✅ | `lib/screens/`, `lib/widgets/` |
| 8 | GitHub deposu, README.md, .gitignore | ✅ | Bu depo |
| 9 | Ekranlar arası gezinme, veri aktarımı, geri dönme | ✅ | `lib/routes/app_routes.dart`, `lib/screens/main_shell.dart` |

**Aşama 1'de bilerek YAPILMAYANLAR** (ödev metnine göre zorunlu değil):
- Gerçek REST API bağlantısı yok. Veriler `lib/data/mock_data.dart` içindeki örnek verilerdir.
- Veritabanı yok. Değişiklikler bellekte tutulur, uygulama kapanınca sıfırlanır.
- `lib/services/api_service.dart` yalnızca Aşama 2 için hazırlanmış bir taslaktır ve örnek veri döndürür.

Ekranlar: Panel, Masalar / Doluluk, Siparişler, Sipariş Detayı, Yeni Sipariş, Müşteri Yorumları,
Yorum Detayı, İstatistikler, Ayarlar (+ yan menü).

---

## ⏳ Aşama 2 – REST API, JSON ve durum yönetimi (planlanan)

| Görev | Sorumlu | FG |
|---|---|---|
| MockAPI.io'da `tables`, `orders`, `reviews` kaynaklarının oluşturulması | Arda DIRIK | FG6 |
| `ApiService`'in `http` paketiyle yazılması (GET / POST / PUT / DELETE) | Arda DIRIK | FG6, FG10–12 |
| JSON ↔ model dönüşümleri (`fromJson` / `toJson` hazır, API'ye uyarlanacak) | Arda DIRIK | FG6 |
| Yükleniyor / hata / “Tekrar dene” durumları | Arda DIRIK | FG20 |
| `provider` paketiyle `ChangeNotifierProvider`; ekranların `context.watch`'a geçmesi | Faruk KÜÇÜKŞİMŞEK | – |
| Masalar ve yorumların API'den gelmesi, PUT ile güncelleme | Arda YİPEL | FG3, FG5, FG13, FG15 |

## ⏳ Aşama 3 – Kalıcı veri depolama (planlanan)

| Görev | Sorumlu | FG |
|---|---|---|
| `sqflite` ile `orders`, `reviews`, `tables` tabloları (DatabaseHelper) | Arda YİPEL | FG19 |
| `shared_preferences` ile tema, bildirim ve uyarı eşiği tercihleri | Arda YİPEL | FG17, FG18 |
| İnternet yokken yerel veriden gösterme (çevrimdışı mod) | Arda DIRIK | FG19 |
| Doluluk eşiği aşılınca uyarı, tema tercihini açılışta yükleme | Faruk KÜÇÜKŞİMŞEK | FG17, FG18 |

## ⏳ Aşama 4 – Test, hata yönetimi ve son hâl (planlanan)

| Görev | Sorumlu |
|---|---|
| `fl_chart` ile istatistik grafikleri, genel düzenleme, sunum | Faruk KÜÇÜKŞİMŞEK |
| Sipariş ve API testleri, hata düzeltme | Arda DIRIK |
| Veritabanı testleri, arayüz iyileştirmeleri | Arda YİPEL |
| Teknik dokümantasyonun tamamlanması | Herkes |
