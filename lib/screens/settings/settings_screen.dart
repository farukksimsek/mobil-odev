import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../providers/settings_controller.dart';
import '../../utils/formatters.dart';

/// Ayarlar ekranı: tema, bildirim ve doluluk uyarı eşiği tercihleri.
/// (Aşama 3'te bu tercihler SharedPreferences ile kalıcı hale getirilecek.)
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsController.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            const _Header('Restoran'),
            const ListTile(
              leading: Icon(Icons.storefront_outlined),
              title: Text('Restoran'),
              subtitle: Text(MockData.restaurantName),
            ),
            const _Header('Görünüm'),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Karanlık tema'),
              subtitle: const Text('Uygulamanın renk temasını değiştirir'),
              value: settings.isDarkMode,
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
                'Doluluk ${Fmt.percent(settings.occupancyAlertThreshold)} '
                'üzerine çıkınca uyar',
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Slider(
                value: settings.occupancyAlertThreshold,
                min: 0.5,
                max: 1.0,
                divisions: 10,
                label: Fmt.percent(settings.occupancyAlertThreshold),
                onChanged: settings.notificationsEnabled
                    ? settings.setOccupancyAlertThreshold
                    : null,
              ),
            ),
            const _Header('Hakkında'),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('RESTFOOD'),
              subtitle: const Text('Sürüm 1.0.0 • AFA Grubu'),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'RESTFOOD',
                applicationVersion: '1.0.0 (Aşama 1)',
                applicationLegalese:
                    'AFA Grubu: Faruk Küçükşimşek, Arda Dırık, Arda Yipel',
              ),
            ),
          ],
        ),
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
