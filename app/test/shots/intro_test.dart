import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hasgram/app.dart';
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
  testWidgets('tanıtım ekranları', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          priceProvider.overrideWith(
            (ref) => Completer<PriceSnapshot>().future,
          ),
          intradayProvider.overrideWith((ref) async => const <IntradayPoint>[]),
        ],
        child: const HasgramApp(),
      ),
    );
    await tester.runAsync(
      () => precacheImage(
        const AssetImage('assets/brand/wordmark.png'),
        tester.element(find.byType(HasgramApp)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    for (var i = 1; i <= 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      await expectLater(
        find.byType(HasgramApp),
        matchesGoldenFile('../../shots/tanitim_$i.png'),
      );
      await tester.tap(find.byType(FilledButton).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(prefs.getBool('intro_seen_v1'), isTrue);
    expect(find.text('Hadi Başlayalım'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
