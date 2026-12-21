import 'package:flutter/material.dart';

/// Kullanıcı tercihlerini (tema, bildirimler, doluluk uyarı eşiği) tutar.
///
/// Aşama 1'de tercihler yalnızca bellekte tutulur.
/// Aşama 3'te `shared_preferences` paketi ile cihaza kalıcı olarak kaydedilecek.
class SettingsController extends ChangeNotifier {
  SettingsController._();

  static final SettingsController instance = SettingsController._();

  ThemeMode _themeMode = ThemeMode.light;
  bool _notificationsEnabled = true;
  double _occupancyAlertThreshold = 0.85;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get notificationsEnabled => _notificationsEnabled;
  double get occupancyAlertThreshold => _occupancyAlertThreshold;

  void setDarkMode(bool value) {
    _themeMode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void setOccupancyAlertThreshold(double value) {
    _occupancyAlertThreshold = value;
    notifyListeners();
  }
}
