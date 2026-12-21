import 'package:flutter/material.dart';

import 'providers/settings_controller.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

/// Kök widget: tema, başlangıç ekranı ve sayfa yönlendirmeleri burada tanımlanır.
class RestFoodApp extends StatelessWidget {
  const RestFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsController.instance;
    // Tema tercihi değiştiğinde bütün uygulama yeniden çizilir.
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        title: 'RESTFOOD',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: settings.themeMode,
        initialRoute: AppRoutes.home,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}
