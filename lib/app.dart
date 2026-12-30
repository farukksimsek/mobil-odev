import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/restaurant_store.dart';
import 'providers/settings_controller.dart';
import 'routes/app_routes.dart';
import 'services/restaurant_api.dart';
import 'theme/app_theme.dart';

/// Provider'ları uygulamanın en üstüne yerleştirir.
///
/// [api] dışarıdan verilir; böylece testlerde sahte bir API kullanılabilir.
class RestFoodRoot extends StatelessWidget {
  final RestaurantApi api;

  const RestFoodRoot({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Store oluşturulur oluşturulmaz veriler API'den yüklenmeye başlar.
        ChangeNotifierProvider(create: (_) => RestaurantStore(api)..loadAll()),
        ChangeNotifierProvider(create: (_) => SettingsController()),
      ],
      child: const RestFoodApp(),
    );
  }
}

/// Kök widget: tema, başlangıç ekranı ve sayfa yönlendirmeleri burada tanımlanır.
class RestFoodApp extends StatelessWidget {
  const RestFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Tema tercihi değişince MaterialApp yeniden çizilir.
    final themeMode = context.watch<SettingsController>().themeMode;
    return MaterialApp(
      title: 'RESTFOOD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      initialRoute: AppRoutes.home, // başlangıç ekranı: Panel
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
