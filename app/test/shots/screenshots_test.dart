import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hasgram/app.dart';
import 'package:hasgram/core/privacy.dart';
import 'package:hasgram/data/app_store.dart';
import 'package:hasgram/data/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
    TestWidgetsFlutterBinding.ensureInitialized();
    final outfit = FontLoader('Outfit');
    for (final asset in const [
      'assets/fonts/Outfit-400.ttf',
      'assets/fonts/Outfit-500.ttf',
      'assets/fonts/Outfit-600.ttf',
      'assets/fonts/Outfit-700.ttf',
    ]) {
      outfit.addFont(rootBundle.load(asset));
    }
    await outfit.load();
    final liraFallback = FontLoader('LiraFallback')
      ..addFont(rootBundle.load('assets/fonts/DejaVuSans.ttf'));
    await liraFallback.load();
    final materialIcons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await materialIcons.load();
  });
  testWidgets('tüm ana ekran görüntüleri', (tester) async {
    final fake = {
      'updated_at': '2099-11-21T12:00:00+03:00',
      'as_of': '21.11.2026',
      'source': 'TCMB',
      'stale': false,
      'gram_has': 5756.42,
      'ons_try': 179040.2,
      'usd_try': 44.12,
      'eur_try': 51.05,
      'gumus_gram': 72.40,
      'piyasa': [
        {
          'key': 'has',
          'name': 'Has Altın',
          'unit': 'gram',
          'alis': 5740.0,
          'satis': 5780.0,
        },
        {
          'key': 'gram',
          'name': 'Gram Altın',
          'unit': 'gram',
          'alis': 5710.0,
          'satis': 5775.0,
        },
        {
          'key': 'ceyrek',
          'name': 'Çeyrek Altın',
          'unit': 'adet',
          'alis': 9200.0,
          'satis': 9475.0,
        },
        {
          'key': 'yarim',
          'name': 'Yarım Altın',
          'unit': 'adet',
          'alis': 18400.0,
          'satis': 18950.0,
        },
        {
          'key': 'tam',
          'name': 'Tam Altın',
          'unit': 'adet',
          'alis': 36800.0,
          'satis': 37900.0,
        },
        {
          'key': 'ata',
          'name': 'Ata Altın',
          'unit': 'adet',
          'alis': 38000.0,
          'satis': 39100.0,
        },
        {
          'key': 'bilezik22',
          'name': '22 Ayar Bilezik',
          'unit': 'gram',
          'alis': 5200.0,
          'satis': 5380.0,
        },
        {
          'key': 'gumus',
          'name': 'Gram Gümüş',
          'unit': 'gram',
          'alis': 71.20,
          'satis': 73.60,
        },
        {
          'key': 'usd',
          'name': 'Dolar',
          'unit': 'döviz',
          'alis': 44.10,
          'satis': 44.30,
        },
        {
          'key': 'eur',
          'name': 'Euro',
          'unit': 'döviz',
          'alis': 51.00,
          'satis': 51.30,
        },
        {
          'key': 'gbp',
          'name': 'Sterlin',
          'unit': 'döviz',
          'alis': 58.20,
          'satis': 58.60,
        },
      ],
      'types': [
        {
          'key': 'gram',
          'name': 'Gram Altın',
          'has_gram': .995,
          'has_value': 5727.64,
          'change_pct': 0.14,
        },
        {
          'key': 'ceyrek',
          'name': 'Çeyrek Altın',
          'has_gram': 1.603,
          'has_value': 9227.54,
          'change': {'dailyPercent': -0.08},
        },
        {
          'key': 'yarim',
          'name': 'Yarım Altın',
          'has_gram': 3.206,
          'has_value': 18455.08,
          'change_pct': 0.31,
        },
        {
          'key': 'tam',
          'name': 'Tam Altın',
          'has_gram': 6.412,
          'has_value': 36910.16,
          'change_pct': -0.22,
        },
        {
          'key': 'cumhuriyet',
          'name': 'Cumhuriyet',
          'has_gram': 6.609,
          'has_value': 38043.7,
          'change_pct': 0.19,
        },
        {
          'key': 'bilezik22',
          'name': '22 Ayar Bilezik',
          'has_gram': .916,
          'has_value': 5272.88,
          'change_pct': -0.11,
        },
      ],
      'history': [],
    };
    SharedPreferences.setMockInitialValues({
      PriceRepository.cacheKey: jsonEncode(fake),
      'intro_seen_v1': true,
      'holdings': jsonEncode([
        {'id': 'h1', 'type': 'ceyrek', 'amount': 3, 'note': ''},
        {'id': 'h2', 'type': 'gram', 'amount': 10, 'note': ''},
      ]),
      'budget_v1': jsonEncode(BudgetData.samples.toJson()),
    });
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final price = PriceSnapshot.fromJson(fake);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          priceProvider.overrideWith((ref) async => price),
          intradayProvider.overrideWith((ref) async => _intradaySeries(12)),
          historyProvider.overrideWith((ref) async => _historySeries(40)),
          seriesProvider.overrideWith(
            (ref, range) async => _intradaySeries(40),
          ),
          for (final range in const ['1g', '1h', '1a', '3a', '1y'])
            seriesProvider(
              range,
            ).overrideWith((ref) async => _intradaySeries(40)),
        ],
        child: const HasgramApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(
      () => precacheImage(
        const AssetImage('assets/brand/wordmark.png'),
        tester.element(find.byType(HasgramApp)),
      ),
    );
    await tester.pump();
    Directory('shots').createSync(recursive: true);
    for (final item in {
      'ana_sayfa': '/',
      'hesapla': '/hesapla',
      'altinlarim': '/altinlarim',
      'butce': '/butce',
      'hedef': '/hedef',
      'dugun_taki_defteri': '/dugun',
      'grafik': '/grafik',
      'fiyat_alarmi': '/alarm',
      'zekat': '/zekat',
      'ayarlar': '/ayarlar',
      'alis_satis': '/piyasa',
    }.entries) {
      if (const {
        '/',
        '/hesapla',
        '/altinlarim',
        '/butce',
      }.contains(item.value)) {
        router.go(item.value);
      } else {
        router.push(item.value);
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await expectLater(
        find.byType(HasgramApp),
        matchesGoldenFile('../../shots/${item.key}.png'),
      );
    }
    // Gizlilik: tutarlar gizli ana sayfa ve PIN kilit ekranı.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HasgramApp)),
    );
    router.go('/');
    container.read(hideAmountsProvider.notifier).set(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await expectLater(
      find.byType(HasgramApp),
      matchesGoldenFile('../../shots/ana_sayfa_gizli.png'),
    );
    await container.read(pinLockProvider.notifier).setPin('1234');
    container.read(pinLockProvider.notifier).lock();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(HasgramApp),
      matchesGoldenFile('../../shots/kilit.png'),
    );
    expect(container.read(pinLockProvider.notifier).unlock('0000'), isFalse);
    expect(container.read(pinLockProvider), isTrue);
    expect(container.read(pinLockProvider.notifier).unlock('1234'), isTrue);
    expect(container.read(pinLockProvider), isFalse);
    expect(prefs.getString('privacy_pin_hash'), isNot(contains('1234')));
    await container.read(pinLockProvider.notifier).wipe();
    expect(prefs.getString('holdings'), isNull);
    expect(container.read(pinLockProvider.notifier).enabled, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

const _wave = <double>[
  0,
  8,
  3,
  16,
  11,
  27,
  19,
  34,
  28,
  45,
  37,
  51,
  43,
  62,
  55,
  71,
  60,
  78,
  69,
  86,
];

List<IntradayPoint> _intradaySeries(int count) => List.generate(
  count,
  (i) => IntradayPoint(
    DateTime(2026, 11, 21).add(Duration(hours: i)),
    5660 + _wave[i % _wave.length] + (i ~/ _wave.length) * 18,
  ),
);

List<HistoryPoint> _historySeries(int count) => List.generate(
  count,
  (i) => HistoryPoint(
    DateTime(2026, 10, 1).add(Duration(days: i)),
    5480 + _wave[i % _wave.length] + (i ~/ _wave.length) * 22,
  ),
);
