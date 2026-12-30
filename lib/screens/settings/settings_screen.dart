import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/static_data.dart';
import '../../providers/settings_controller.dart';
import '../../utils/formatters.dart';

/// Ayarlar ekranı: tema, bildirim ve doluluk uyarı eşiği tercihleri.
///
/// Tercihler Provider'daki [SettingsController]'da tutulur; tema değişince
/// MaterialApp onu dinlediği için bütün uygulama anında yeniden çizilir.
/// Aşama 3'te SharedPreferences ile cihaza kaydedilerek kalıcı hale getirilecek.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final isDark = settings.isDarkMode;
    final threshold = settings.occupancyAlertThreshold;
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const _Header('Restoran'),
          const ListTile(
            leading: Icon(Icons.storefront_outlined),
            title: Text('Restoran'),
            subtitle: Text(StaticData.restaurantName),
          ),
          const _Header('Görünüm'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Karanlık tema'),
            subtitle: const Text('Uygulamanın renk temasını değiştirir'),
            value: isDark,
            onChanged: settings.setDarkMode,
          ),
          const _Header('Bildirimler'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Yeni sipariş / yorum bildirimleri'),
            value: settings.notificationsEnabled,
            onChanged: settings.setNotifications,
          ),
          ListTile(
            leading: const Icon(Icons.warning_amber_rounded),
            title: const Text('Doluluk uyarı eşiği'),
            subtitle: Text(
              'Doluluk ${Fmt.percent(threshold)} üzerine çıkınca uyar',
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Slider(
              value: threshold,
              min: 0.5,
              max: 1.0,
              divisions: 10,
              label: Fmt.percent(threshold),
              onChanged: settings.notificationsEnabled
                  ? settings.setOccupancyAlertThreshold
                  : null,
            ),
          ),
          const _Header('Hakkında'),
          ListTile(
            leading: Image.asset(
              'assets/images/logo.png',
              width: 32,
              height: 32,
            ),
            title: const Text('RESTFOOD'),
            subtitle: const Text('Sürüm 2.0.0 (Aşama 2) • AFA Grubu'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'RESTFOOD',
              applicationVersion: '2.0.0 (Aşama 2)',
              applicationIcon: Image.asset(
                'assets/images/logo.png',
                width: 48,
                height: 48,
              ),
              applicationLegalese:
                  'AFA Grubu: Faruk Küçükşimşek, Arda Dırık, Arda Yipel',
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;

  const _Header(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
