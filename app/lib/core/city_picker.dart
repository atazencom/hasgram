import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../data/app_store.dart';
import '../data/iller.dart';
import '../data/models.dart';
import 'theme.dart';

String ilAdi(String slug) =>
    iller.where((e) => e.$2 == slug).map((e) => e.$3).firstOrNull ?? slug;

/// Konumdan en yakın il merkezi (cihazda hesaplanır).
String nearestIl(double lat, double lon) {
  var best = iller.first.$2;
  var bestD = double.infinity;
  for (final x in iller) {
    final dy = x.$4 - lat;
    final dx = (x.$5 - lon) * _cosDeg(lat);
    final d = dx * dx + dy * dy;
    if (d < bestD) {
      bestD = d;
      best = x.$2;
    }
  }
  return best;
}

double _cosDeg(double deg) => math.cos(deg * math.pi / 180);

String _time(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Seçili il ve fiyat kaynağı satırı; dokununca il seçimi açılır.
class CityBar extends ConsumerWidget {
  const CityBar({super.key, this.dense = false});
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slug = ref.watch(selectedCityProvider);
    final city = ref.watch(priceProvider).valueOrNull?.city;
    final String title, sub;
    if (slug == null) {
      title = 'Türkiye geneli';
      sub = 'Şehrinin kuyumcu fiyatı için il seç';
    } else if (city == null) {
      title = ilAdi(slug);
      sub = 'Yerel fiyat yok, Türkiye geneli gösteriliyor';
    } else {
      title = city.label;
      sub = city.old
          ? 'Son güncelleme ${city.updatedAt.day}.${city.updatedAt.month} ${_time(city.updatedAt)}'
          : 'Canlı · ${_time(city.updatedAt)} · ilde olmayan ürünlerde Türkiye geneli';
    }
    return Material(
      color: AppColors.soft,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showCityPicker(context),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: dense ? 8 : 11,
          ),
          child: Row(
            children: [
              const Icon(Icons.place_outlined, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                'Değiştir',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const Icon(Icons.expand_more, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showCityPicker(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => const _CitySheet(),
);

class _CitySheet extends ConsumerStatefulWidget {
  const _CitySheet();
  @override
  ConsumerState<_CitySheet> createState() => _CitySheetState();
}

class _CitySheetState extends ConsumerState<_CitySheet> {
  String query = '';
  String? message;
  bool locating = false;

  void _pick(String? slug) {
    ref.read(selectedCityProvider.notifier).set(slug);
    Navigator.of(context).pop();
  }

  Future<void> _locate() async {
    setState(() {
      locating = true;
      message = 'Konum alınıyor…';
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw 'Konum servisi kapalı, listeden il seçebilirsin.';
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        throw 'Konum izni verilmedi, listeden il seçebilirsin.';
      }
      final pos =
          await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
              timeLimit: Duration(seconds: 15),
            ),
          );
      if (!mounted) return;
      _pick(nearestIl(pos.latitude, pos.longitude));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        locating = false;
        message = e is String
            ? e
            : 'Konum alınamadı, listeden il seçebilirsin.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(selectedCityProvider);
    final have =
        ref.watch(cityListProvider).valueOrNull ?? const <String, CityPrices>{};
    final q = query.trim().toLowerCase();
    bool match((int, String, String, double, double) x) =>
        q.isEmpty || x.$3.toLowerCase().contains(q) || x.$2.contains(q);
    final local = iller
        .where((x) => have.containsKey(x.$2) && match(x))
        .toList();
    final rest = iller
        .where((x) => !have.containsKey(x.$2) && match(x))
        .toList();

    Widget tile(String? slug, String name, {String? sub}) => ListTile(
      dense: true,
      title: Text(name),
      subtitle: sub == null ? null : Text(sub),
      trailing: selected == slug
          ? const Icon(Icons.check, color: AppColors.up)
          : null,
      onTap: () => _pick(slug),
    );

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.muted,
        ),
      ),
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Şehrin', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                const Text(
                  'Seçtiğin ilin kuyumcu fiyatı; kartlarda, hesaplamada ve cüzdanında kullanılır.',
                  style: TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: locating ? null : _locate,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Konumumu kullan'),
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    message!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'İl ara',
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => query = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: controller,
              children: [
                if (q.isEmpty) tile(null, 'Türkiye geneli'),
                if (local.isNotEmpty) header('Yerel fiyatı olan iller'),
                for (final x in local)
                  tile(
                    x.$2,
                    x.$3,
                    sub: have[x.$2]!.kind == 'oda'
                        ? 'Kuyumcu fiyatı'
                        : 'Piyasa fiyatı',
                  ),
                if (rest.isNotEmpty) header('Diğer iller (Türkiye geneli)'),
                for (final x in rest) tile(x.$2, x.$3),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
