# RESTFOOD 🍽️

**RESTFOOD**, restoran işletmecilerinin ve personelinin restoranın **anlık doluluk oranını**, **alınan siparişleri** ve **müşteri yorumlarını** tek bir mobil uygulamadan takip edebilmesi için geliştirilen bir Flutter uygulamasıdır.

> Mobil Uygulama Geliştirme dersi dönem projesi. Şu an **Aşama 1**'deyiz: temel arayüzler ve ekranlar arası gezinme tamamlandı, veriler geçici örnek verilerdir.

## Projenin Amacı

Küçük ve orta ölçekli restoranlarda masa durumu, siparişler ve müşteri geri bildirimleri genellikle kâğıt, sözlü iletişim ve farklı platformlar üzerinden dağınık şekilde takip edilir. RESTFOOD bu bilgileri tek bir panelde toplayarak:

- Masaların boş / dolu / rezerve durumunun ve kişi bazlı doluluk oranının anlık görülmesini,
- Siparişlerin oluşturulmasını, durumlarının (bekliyor → hazırlanıyor → servis edildi → ödendi) takip edilmesini,
- Müşteri yorumlarının puana göre incelenip yanıtlanmasını,
- Günlük ciro, haftalık sipariş ve saatlik doluluk istatistiklerinin görülmesini sağlar.

## Grup Bilgileri

**Grup adı:** AFA

| Ad Soyad | Öğrenci No | GitHub | Sorumluluk |
|---|---|---|---|
| Faruk KÜÇÜKŞİMŞEK | 240508024 | [@farukksimsek](https://github.com/farukksimsek) | Uygulama iskeleti, tema, gezinme, Panel / İstatistik / Ayarlar, durum yönetimi |
| Arda DIRIK | 240508003 | [@ardadirik52-wq](https://github.com/ardadirik52-wq) | Siparişler (listeleme, detay, ekleme formu), REST API ve JSON |
| Arda YİPEL | 240508009 | [@ArdaYipel](https://github.com/ArdaYipel) | Masalar / doluluk, müşteri yorumları, yerel veri depolama |

## Temel Özellikler

- 📊 **Panel:** anlık doluluk göstergesi, aktif sipariş, günlük ciro, ortalama puan, son siparişler ve son yorum
- 🪑 **Masalar / Doluluk:** masaların ızgara görünümü, duruma göre filtreleme, masa durumu ve misafir sayısı güncelleme
- 🧾 **Siparişler:** arama (sipariş no / masa / ürün), duruma göre filtreleme, detay, durum güncelleme, silme
- ➕ **Yeni sipariş:** masa seçimi, menüden adet seçimi, not, form doğrulama
- ⭐ **Yorumlar:** ortalama puan ve puan dağılımı, puana göre filtre, sıralama, yorum detayı ve işletme yanıtı
- 📈 **İstatistikler:** haftalık sipariş ve saatlik doluluk grafikleri, sipariş durum dağılımı
- ⚙️ **Ayarlar:** karanlık tema, bildirim tercihi, doluluk uyarı eşiği

## Ekranlar

| Panel | Masalar | Siparişler |
|---|---|---|
| ![](docs/screenshots/01_panel.png) | ![](docs/screenshots/02_masalar.png) | ![](docs/screenshots/03_siparisler.png) |
| **Sipariş Detayı** | **Yeni Sipariş** | **Yorumlar** |
| ![](docs/screenshots/04_siparis_detay.png) | ![](docs/screenshots/05_siparis_ekle.png) | ![](docs/screenshots/06_yorumlar.png) |
| **Yorum Detayı** | **İstatistikler** | **Ayarlar** |
| ![](docs/screenshots/07_yorum_detay.png) | ![](docs/screenshots/08_istatistik.png) | ![](docs/screenshots/09_ayarlar.png) |

## Kullanılan / Planlanan Teknolojiler

| Teknoloji | Kullanım amacı | Aşama |
|---|---|---|
| Flutter & Dart | Mobil uygulama geliştirme | 1 ✅ |
| Material Design 3 | Arayüz bileşenleri, açık/koyu tema | 1 ✅ |
| Navigator + adlandırılmış rotalar, NavigationBar, Drawer | Ekranlar arası gezinme | 1 ✅ |
| `provider` | Durum yönetimi (ChangeNotifierProvider) | 2 |
| `http` | REST API istekleri | 2 |
| MockAPI.io | Masalar, siparişler ve yorumlar için REST API | 2 |
| `sqflite` + `path` | Sipariş ve yorumların cihazda saklanması (çevrimdışı) | 3 |
| `shared_preferences` | Tema, bildirim ve uyarı eşiği tercihleri | 3 |
| `intl` | Tarih ve para birimi biçimlendirme | 3 |
| `fl_chart` | Gelişmiş istatistik grafikleri | 4 |

## Klasör Yapısı

```
lib/
├── main.dart              # Giriş noktası
├── app.dart               # MaterialApp, tema ve rotalar
├── data/                  # Aşama 1 örnek verileri (mock_data.dart)
├── models/                # Order, RestaurantTable, Review, MenuItem (+ fromJson/toJson)
├── providers/             # RestaurantStore, SettingsController (ChangeNotifier)
├── routes/                # AppRoutes: rota adları ve onGenerateRoute
├── screens/               # Her ekran kendi klasöründe
│   ├── main_shell.dart    # Alt gezinme çubuğu (4 sekme)
│   ├── home/  tables/  orders/  reviews/  statistics/  settings/
├── services/              # ApiService (Aşama 2'de http ile REST API)
├── theme/                 # AppTheme: renkler ve tema
├── utils/                 # Biçimlendirme yardımcıları
└── widgets/               # Tekrar kullanılan bileşenler (OrderCard, TableTile, ...)
test/                      # Widget ve birim testleri
docs/screenshots/          # Ekran görüntüleri
```

## Kurulum ve Çalıştırma

Gereksinimler: [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x), Android Studio veya VS Code, bir emülatör ya da fiziksel cihaz.

```bash
# 1. Depoyu klonlayın
git clone https://github.com/farukksimsek/mobil-odev.git
cd mobil-odev

# 2. Paketleri yükleyin
flutter pub get

# 3. Bağlı cihazları kontrol edin
flutter devices

# 4. Uygulamayı çalıştırın
flutter run            # emülatör / telefon
flutter run -d chrome  # tarayıcıda denemek için

# Testleri çalıştırmak için
flutter test
```

> Not: Proje klasörünün yolunda Türkçe karakter (ör. `Masaüstü`) varsa `flutter analyze` hata verebilir. Bu durumda projeyi `C:\projeler\mobil-odev` gibi bir yola klonlayın.

## Yol Haritası

Ayrıntılı aşama planı ve sorumlular: [docs/ASAMALAR.md](docs/ASAMALAR.md)

- [x] **Aşama 1:** Proje önerisi, gereksinimler, ekran taslakları, 9 ekranın temel arayüzü, gezinme altyapısı
- [ ] **Aşama 2:** REST API entegrasyonu, JSON dönüşümleri, Provider ile durum yönetimi
- [ ] **Aşama 3:** SQLite ve SharedPreferences ile kalıcı veri, çevrimdışı kullanım
- [ ] **Aşama 4:** Testler, hata yönetimi, grafik iyileştirmeleri, son düzenlemeler

## Kaynaklar

- [Flutter resmi dokümantasyonu](https://docs.flutter.dev/)
- [Material Design 3](https://m3.material.io/)
- [Dart dili dokümantasyonu](https://dart.dev/guides)
- Yapay zekâ araçları: ChatGPT (ödev maddelerinin özetlenmesi) ve Claude (proje iskeleti, örnek kodlar ve dokümantasyon taslağı). Üretilen kodlar grup üyeleri tarafından incelenmiş ve açıklanabilir hâle getirilmiştir.
