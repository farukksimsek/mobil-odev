import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/restaurant_store.dart';
import '../services/restaurant_api.dart';

/// Verinin yüklenme durumuna göre doğru görünümü seçer:
///  * yükleniyor  → dönen gösterge
///  * hata        → hata mesajı + "Tekrar dene" düğmesi
///  * yüklendi    → [builder] ile verilen asıl içerik
class LoadStateView extends StatelessWidget {
  final WidgetBuilder builder;

  const LoadStateView({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RestaurantStore>();
    switch (store.status) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Veriler yükleniyor...'),
            ],
          ),
        );
      case LoadStatus.error:
        return ErrorView(
          message: store.errorMessage ?? 'Veriler alınamadı.',
          onRetry: store.loadAll,
        );
      case LoadStatus.loaded:
        return builder(context);
    }
  }
}

/// Hata durumunda gösterilen ortak görünüm.
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 56, color: scheme.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tekrar dene'),
            ),
          ],
        ),
      ),
    );
  }
}

/// API işlemi başarısız olursa kullanıcıya SnackBar ile hata gösterir.
/// Başarılı olursa true döner.
Future<bool> runApiAction(
  BuildContext context,
  Future<void> Function() action, {
  String? successMessage,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final errorColor = Theme.of(context).colorScheme.error;
  try {
    await action();
    if (successMessage != null) {
      messenger.showSnackBar(SnackBar(content: Text(successMessage)));
    }
    return true;
  } catch (e) {
    final text = e is ApiException ? e.message : 'İşlem başarısız oldu.';
    messenger.showSnackBar(
      SnackBar(content: Text(text), backgroundColor: errorColor),
    );
    return false;
  }
}
