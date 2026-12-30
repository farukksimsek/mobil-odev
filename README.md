# RESTFOOD 🍽️

**RESTFOOD**, restoran işletmecilerinin ve personelinin restoranın **anlık doluluk oranını**, **alınan siparişleri** ve **müşteri yorumlarını** tek bir mobil uygulamadan takip edebilmesi için geliştirilen bir Flutter uygulamasıdır.

> Mobil Uygulama Geliştirme dersi dönem projesi. Proje 3 aşamada geliştirilir. Bu sürüm **Aşama 2**'dir: Aşama 1'in arayüzlerine REST API, JSON dönüşümleri ve Provider ile durum yönetimi eklendi.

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
| Faruk KÜÇÜKŞİMŞEK | 240508024 | [@farukksimsek](https://github.com/farukksimsek) | Uygulama iskeleti, tema, gezinme, Panel / İstatistik / Ayarlar |
| Arda DIRIK | 240508003 | [@ardadirik52-wq](https://github.com/ardadirik52-wq) | Siparişler (listeleme, detay, ekleme formu), Aşama 2'de REST API ve JSON |
| Arda YİPEL | 240508009 | [@ArdaYipel](https://github.com/ArdaYipel) | Masalar / doluluk, müşteri yorumları, Aşama 3'te yerel veri depolama |

## Temel Özellikler

- 📊 **Panel:** anlık doluluk göstergesi, aktif sipariş, günlük ciro, ortalama puan, son siparişler ve son yorum
- 🪑 **Masalar / Doluluk:** masaların ızgara görünümü, duruma göre filtreleme, masa durumu ve misafir sayısı güncelleme
- 🧾 **Siparişler:** arama (sipariş no / masa / ürün), duruma göre filtreleme, detay, durum güncelleme, silme
- ➕ **Yeni sipariş:** masa seçimi, menüden adet seçimi, not, form doğrulama
- ⭐ **Yorumlar:** ortalama puan ve puan dağılımı, puana göre filtre, sıralama, yorum detayı ve işletme yanıtı
- 📈 **İstatistikler:** haftalık sipariş ve saatlik doluluk grafikleri, sipariş durum dağılımı
- ⚙️ **Ayarlar:** karanlık tema, bildirim tercihi, doluluk uyarı eşiği
- 🌐 **REST API:** veriler API'den JSON olarak gelir; yükleniyor / hata / tekrar dene ekranları

## Ekranlar

| Panel | Masalar | Siparişler |
|---|---|---|
| ![](docs/screenshots/01_panel.png) | ![](docs/screenshots/02_masalar.png) | ![](docs/screenshots/03_siparisler.png) |
| **Sipariş Detayı** | **Yeni Sipariş** | **Yorumlar** |
| ![](docs/screenshots/04_siparis_detay.png) | ![](docs/screenshots/05_siparis_ekle.png) | ![](docs/screenshots/06_yorumlar.png) |
| **Yorum Detayı** | **İstatistikler** | **Ayarlar** |
| ![](docs/screenshots/07_yorum_detay.png) | ![](docs/screenshots/08_istatistik.png) | ![](docs/screenshots/09_ayarlar.png) |

## Ekran Taslakları ve Gezinme Diyagramı

Ekran taslakları **draw.io (diagrams.net)** ile hazırlandı. Kaynak dosya: [`docs/tasarim/RESTFOOD_ekran_taslaklari.drawio`](docs/tasarim/RESTFOOD_ekran_taslaklari.drawio).
Dosyayı [app.diagrams.net](https://app.diagrams.net) adresinde açıp düzenleyebilirsiniz. İlk sayfada ekran taslakları, ikinci sayfada gezinme diyagramı vardır.

![Ekran taslakları](docs/tasarim/00_tum_taslaklar.png)

![Gezinme diyagramı](docs/gezinme_diyagrami.png)

## Proje Aşamaları

Proje, dönem boyunca 3 aşamada geliştirilir. Her aşama bir öncekinin üzerine kurulur.
Ayrıntılı görev listesi ve sorumlular: [docs/ASAMALAR.md](docs/ASAMALAR.md)

### ✅ Aşama 1: Kapsam, gereksinimler ve temel arayüz (tamamlandı)

- Proje önerisi, 20 numaralı fonksiyonel gereksinim (FG1–FG20), görev dağılımı
- draw.io ile 10 ekran taslağı ve gezinme diyagramı
- Flutter ile 9 ekranın temel arayüzü; her ekran ayrı bir Dart dosyasında
- Ekranlar arası gezinme: `NavigationBar` (4 sekme), `Drawer`, adlandırılmış rotalar (`Navigator.pushNamed`)
- Ekranlar arası veri aktarımı (`arguments` ile `Order` / `Review` nesnesi, masa numarası) ve geri dönme (`Navigator.pop`, geri dönüş mesajı)
- Form ve doğrulama (yeni sipariş, yorum yanıtı)
- Durum yönetimi: `StatefulWidget` + `setState`, tema için `ValueNotifier`
- Veriler: `lib/data/mock_data.dart` içindeki **geçici örnek veriler**. Uygulama kapanınca sıfırlanır.

### ✅ Aşama 2: REST API, JSON ve durum yönetimi (bu sürüm)

- REST uç noktaları: `GET/PUT /tables`, `GET/POST/PUT/DELETE /orders`, `GET/PUT /reviews`, `GET /menu`
- `RestaurantApi` sözleşmesi ve iki gerçekleştirmesi:
  - `HttpRestaurantApi`: `http` paketiyle gerçek sunucuya (ör. MockAPI.io) istek atar; zaman aşımı, durum kodu ve bağlantı hataları `ApiException` ile yönetilir
  - `LocalJsonApi`: `assets/data/*.json` dosyalarını sahte sunucu gibi kullanır (internet ve hesap gerekmez)
- Modellerde `fromJson` / `toJson` dönüşümleri (MockAPI'nin metin `id` değerleri de okunur)
- `provider` paketi ile merkezi durum yönetimi: `RestaurantStore` ve `SettingsController` (`ChangeNotifier`), ekranlarda `context.watch` / `context.read`
- Yükleniyor / hata / "Tekrar dene" durumları (`LoadStateView`), Panel'de aşağı çekerek yenileme
- İşlem sırasında ilerleme göstergesi ve hata olursa SnackBar ile anlaşılır mesaj (FG20)
- `http/testing` `MockClient` ile API testleri, sahte API ile widget testleri

### ⏳ Aşama 3: Yerel veri, testler ve son sürüm (planlanan)

- `sqflite` ile siparişlerin ve yorumların cihazda saklanması (çevrimdışı kullanım)
- `shared_preferences` ile tema, bildirim ve uyarı eşiği tercihlerinin kalıcı olması
- `fl_chart` ile gelişmiş istatistik grafikleri, `intl` ile tarih ve para biçimlendirme
- Birim ve widget testlerinin genişletilmesi, hata düzeltmeleri, son dokümantasyon

## Kullanılan / Planlanan Teknolojiler

| Teknoloji | Kullanım amacı | Aşama |
|---|---|---|
| Flutter & Dart | Mobil uygulama geliştirme | 1 ✅ |
| Material Design 3 | Arayüz bileşenleri, açık/koyu tema | 1 ✅ |
| Navigator, adlandırılmış rotalar, NavigationBar, Drawer | Ekranlar arası gezinme ve veri aktarımı | 1 ✅ |
| `StatefulWidget` / `setState`, `ValueNotifier` | Ekran içi durum ve tema | 1 ✅ |
| draw.io | Ekran taslakları ve gezinme diyagramı | 1 ✅ |
| `http` + MockAPI.io | REST API istekleri | 2 ✅ |
| `provider` | Merkezi durum yönetimi | 2 ✅ |
| `sqflite` + `path` | Cihazda veri saklama (çevrimdışı) | 3 |
| `shared_preferences` | Kullanıcı tercihleri | 3 |
| `fl_chart`, `intl` | Grafikler, biçimlendirme | 3 |

## Klasör Yapısı (Aşama 2)

```
lib/
├── main.dart                 # Giriş noktası: API seçimi (gerçek / yerel sahte)
├── app.dart                  # MultiProvider + MaterialApp, tema, rotalar
├── config/api_config.dart    # API_BASE_URL ayarı (--dart-define)
├── data/static_data.dart     # API'den gelmeyen sabit bilgiler (haftalık/saatlik istatistik)
├── models/                   # Order, OrderItem, RestaurantTable, Review, MenuItem (+ fromJson/toJson)
├── providers/                # RestaurantStore, SettingsController (ChangeNotifier)
├── routes/app_routes.dart    # Rota adları ve onGenerateRoute (veri aktarımı)
├── screens/                  # Her ekran kendi klasöründe
├── services/                 # RestaurantApi, HttpRestaurantApi (http), LocalJsonApi (sahte API)
├── theme/  utils/
└── widgets/                  # Ortak bileşenler + LoadStateView (yükleniyor / hata)
assets/data/                  # Sahte API'nin JSON dosyaları (tables, orders, reviews, menu)
assets/images/                # Uygulama logosu
test/                         # API (MockClient), store ve widget testleri
docs/tasarim/  docs/screenshots/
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

## REST API ile çalıştırma

Varsayılan olarak uygulama `assets/data/` içindeki JSON dosyalarını **yerel sahte API** olarak kullanır; internet gerekmez.
Gerçek bir MockAPI.io projesiyle çalıştırmak için:

1. [mockapi.io](https://mockapi.io)'da bir proje açın ve `tables`, `orders`, `reviews`, `menu` kaynaklarını oluşturun (alan adları `assets/data/*.json` ile aynı).
2. Uygulamayı adresle başlatın:

```bash
flutter run --dart-define=API_BASE_URL=https://PROJE-ID.mockapi.io/api/v1
```

API adresi koda yazılmaz ve depoya yüklenmez.

## Kaynaklar

- [Flutter resmi dokümantasyonu](https://docs.flutter.dev/)
- [Material Design 3](https://m3.material.io/)
- [Dart dili dokümantasyonu](https://dart.dev/guides)
- [draw.io / diagrams.net](https://www.drawio.com/): ekran taslakları ve gezinme diyagramı
- [http](https://pub.dev/packages/http), [provider](https://pub.dev/packages/provider), [MockAPI.io](https://mockapi.io)
- Yapay zekâ araçları: ChatGPT (ödev maddelerinin özetlenmesi) ve Claude (proje iskeleti, örnek kodlar ve dokümantasyon taslağı). Üretilen kodlar grup üyeleri tarafından incelenmiş ve açıklanabilir hâle getirilmiştir.
