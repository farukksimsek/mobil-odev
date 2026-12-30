import 'package:flutter/material.dart';

import 'app.dart';
import 'config/api_config.dart';
import 'services/http_restaurant_api.dart';
import 'services/local_json_api.dart';
import 'services/restaurant_api.dart';

/// Uygulamanın giriş noktası.
///
/// API adresi verildiyse (`--dart-define=API_BASE_URL=...`) gerçek REST API,
/// verilmediyse assets içindeki JSON dosyalarıyla çalışan sahte API kullanılır.
void main() {
  final RestaurantApi api = ApiConfig.useRemoteApi
      ? HttpRestaurantApi(ApiConfig.baseUrl)
      : LocalJsonApi();
  runApp(RestFoodRoot(api: api));
}
