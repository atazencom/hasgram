import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

const apiBase = String.fromEnvironment(
  'API_BASE',
  defaultValue: 'https://hasgram.com.tr',
);

class PriceRepository {
  PriceRepository(this.prefs, {Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );
  final SharedPreferences prefs;
  final Dio dio;
  static const cacheKey = 'price_cache_v1';
  PriceSnapshot? cached() {
    final raw = prefs.getString(cacheKey);
    if (raw == null) return null;
    try {
      return PriceSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<PriceSnapshot> fetch() async {
    Object? lastError;
    for (final delay in [
      Duration.zero,
      const Duration(milliseconds: 500),
      const Duration(seconds: 2),
    ]) {
      if (delay != Duration.zero) {
        await Future<void>.delayed(delay);
      }
      try {
        final response = await dio.get<Object>(
          '$apiBase/api/fiyat.php',
          options: Options(responseType: ResponseType.json),
        );
        final body = response.data is String
            ? jsonDecode(response.data! as String)
            : response.data;
        final value = PriceSnapshot.fromJson(
          Map<String, dynamic>.from(body! as Map),
        );
        if (value.gramFine <= 0) {
          throw const FormatException('Geçersiz gram fiyatı');
        }
        await prefs.setString(cacheKey, jsonEncode(value.toJson()));
        return value;
      } catch (e) {
        lastError = e;
      }
    }
    final value = cached();
    if (value != null) return value;
    throw StateError('Fiyatlara ulaşılamadı: $lastError');
  }

  static const cityCacheKey = 'city_cache_v1';

  /// İl kuyumcu fiyatları (/api/il.php). Ulaşılamazsa son iyi veri; o da yoksa boş.
  Future<Map<String, CityPrices>> fetchCities() async {
    Map<String, dynamic>? body;
    try {
      final response = await dio.get<Object>(
        '$apiBase/api/il.php',
        options: Options(responseType: ResponseType.json),
      );
      final data = response.data is String
          ? jsonDecode(response.data! as String)
          : response.data;
      body = Map<String, dynamic>.from(data! as Map);
      await prefs.setString(cityCacheKey, jsonEncode(body));
    } catch (_) {
      try {
        final raw = prefs.getString(cityCacheKey);
        if (raw != null) {
          body = Map<String, dynamic>.from(jsonDecode(raw) as Map);
        }
      } catch (_) {}
    }
    final iller = Map<String, dynamic>.from(body?['iller'] as Map? ?? const {});
    return iller.map(
      (k, v) => MapEntry(
        k,
        CityPrices.fromJson(k, Map<String, dynamic>.from(v as Map)),
      ),
    )..removeWhere((_, v) => v.prices.isEmpty);
  }

  Future<List<IntradayPoint>> fetchSeries(String range) async {
    final response = await dio.get<Object>(
      '$apiBase/api/fiyat.php?seri=$range',
    );
    final body = response.data is String
        ? jsonDecode(response.data! as String)
        : response.data;
    final map = Map<String, dynamic>.from(body! as Map);
    return (map['points'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => IntradayPoint.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.value > 0)
        .toList();
  }

  Future<List<IntradayPoint>> fetchIntraday() => fetchSeries('1g');

  Future<List<HistoryPoint>> fetchHistory() async {
    final response = await dio.get<Object>('$apiBase/api/fiyat.php?gecmis=1');
    final body = response.data is String
        ? jsonDecode(response.data! as String)
        : response.data;
    final map = Map<String, dynamic>.from(body! as Map);
    return (map['history'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => HistoryPoint.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.value > 0)
        .toList();
  }
}

class LocalStore {
  LocalStore(this.prefs);
  final SharedPreferences prefs;
  List<Holding> get holdings =>
      _read('holdings').map(Holding.fromJson).toList();
  List<GiftEntry> get gifts => _read('gifts').map(GiftEntry.fromJson).toList();
  BudgetData get budget {
    final raw = prefs.getString('budget_v1');
    if (raw == null) return BudgetData.samples;
    try {
      return BudgetData.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return BudgetData.samples;
    }
  }

  Map<String, double> get markups => Map<String, dynamic>.from(
    jsonDecode(prefs.getString('markups') ?? '{}'),
  ).map((k, v) => MapEntry(k, (v as num).toDouble()));
  List<Map<String, dynamic>> _read(String key) {
    try {
      return (jsonDecode(prefs.getString(key) ?? '[]') as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHoldings(List<Holding> v) => prefs.setString(
    'holdings',
    jsonEncode(v.map((e) => e.toJson()).toList()),
  );
  Future<void> saveGifts(List<GiftEntry> v) =>
      prefs.setString('gifts', jsonEncode(v.map((e) => e.toJson()).toList()));
  Future<void> saveMarkups(Map<String, double> v) =>
      prefs.setString('markups', jsonEncode(v));
  Future<void> saveBudget(BudgetData v) =>
      prefs.setString('budget_v1', jsonEncode(v.toJson()));
}

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError(),
);
final localStoreProvider = Provider(
  (ref) => LocalStore(ref.watch(sharedPreferencesProvider)),
);
final priceRepositoryProvider = Provider(
  (ref) => PriceRepository(ref.watch(sharedPreferencesProvider)),
);

/// Seçili il (slug); null = Türkiye geneli. Cihazda saklanır.
class CityNotifier extends StateNotifier<String?> {
  CityNotifier(this.prefs) : super(_read(prefs));
  final SharedPreferences prefs;
  static const key = 'hg_il';
  static String? _read(SharedPreferences p) {
    final v = p.getString(key);
    return v == null || v.isEmpty ? null : v;
  }

  void set(String? slug) {
    state = slug == null || slug.isEmpty ? null : slug;
    prefs.setString(key, state ?? '');
  }
}

final selectedCityProvider = StateNotifierProvider<CityNotifier, String?>(
  (ref) => CityNotifier(ref.watch(sharedPreferencesProvider)),
);

/// Yerel fiyatı olan iller (seçim listesi için).
final cityListProvider = FutureProvider<Map<String, CityPrices>>(
  (ref) => ref.watch(priceRepositoryProvider).fetchCities(),
);

/// Güncel fiyat; il seçiliyse o ilin kuyumcu fiyatı ilgili ürünlerde genel piyasa fiyatının yerine geçer.
/// Tüm hesaplamalar (cüzdan, hesapla, alış/satış, alarm) bu sağlayıcıyı kullanır.
final priceProvider = FutureProvider<PriceSnapshot>((ref) async {
  final repo = ref.watch(priceRepositoryProvider);
  final city = ref.watch(selectedCityProvider);
  if (city == null) return repo.fetch();
  final results = await Future.wait<Object>([repo.fetch(), repo.fetchCities()]);
  final snapshot = results[0] as PriceSnapshot;
  final cities = results[1] as Map<String, CityPrices>;
  return snapshot.withCity(cities[city]);
});
final intradayProvider = FutureProvider<List<IntradayPoint>>(
  (ref) => ref.watch(priceRepositoryProvider).fetchIntraday(),
);
final historyProvider = FutureProvider<List<HistoryPoint>>(
  (ref) => ref.watch(priceRepositoryProvider).fetchHistory(),
);
final seriesProvider = FutureProvider.family<List<IntradayPoint>, String>(
  (ref, range) => ref.watch(priceRepositoryProvider).fetchSeries(range),
);

class HoldingsNotifier extends StateNotifier<List<Holding>> {
  HoldingsNotifier(this.store) : super(store.holdings);
  final LocalStore store;
  void add(Holding value) {
    state = [...state, value];
    store.saveHoldings(state);
  }

  void remove(String id) {
    state = state.where((e) => e.id != id).toList();
    store.saveHoldings(state);
  }
}

final holdingsProvider = StateNotifierProvider<HoldingsNotifier, List<Holding>>(
  (ref) => HoldingsNotifier(ref.watch(localStoreProvider)),
);

class GiftsNotifier extends StateNotifier<List<GiftEntry>> {
  GiftsNotifier(this.store) : super(store.gifts);
  final LocalStore store;
  void add(GiftEntry value) {
    state = [...state, value];
    store.saveGifts(state);
  }

  void remove(String id) {
    state = state.where((e) => e.id != id).toList();
    store.saveGifts(state);
  }
}

final giftsProvider = StateNotifierProvider<GiftsNotifier, List<GiftEntry>>(
  (ref) => GiftsNotifier(ref.watch(localStoreProvider)),
);

class BudgetNotifier extends StateNotifier<BudgetData> {
  BudgetNotifier(this.store) : super(store.budget);
  final LocalStore store;
  void save(BudgetData value) {
    state = value;
    store.saveBudget(value);
  }

  void reset() => save(BudgetData.samples);
}

final budgetProvider = StateNotifierProvider<BudgetNotifier, BudgetData>(
  (ref) => BudgetNotifier(ref.watch(localStoreProvider)),
);
