/// REST API ayarları.
///
/// Gerçek bir API (ör. MockAPI.io) kullanmak için uygulamayı adresle başlatın:
///
/// `flutter run --dart-define=API_BASE_URL=https://PROJE-ID.mockapi.io/api/v1`
///
/// Adres verilmezse uygulama `assets/data/*.json` dosyalarını okuyan yerel
/// sahte API ile çalışır ([LocalJsonApi]). Böylece internet veya hesap
/// olmadan da her şey denenebilir.
///
/// API adresi koda gömülmez ve depoya yüklenmez; .env / secrets dosyaları
/// .gitignore içindedir.
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get useRemoteApi => baseUrl.isNotEmpty;

  /// Bir isteğin en fazla bekleme süresi.
  static const Duration timeout = Duration(seconds: 10);
}
