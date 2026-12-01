import 'package:hasgram/app.dart';
import 'package:hasgram/data/app_store.dart';
import 'package:hasgram/data/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));
  testWidgets('ana navigasyon açılır', (tester) async {
    SharedPreferences.setMockInitialValues({'intro_seen_v1': true});
    final prefs = await SharedPreferences.getInstance();
    final price = PriceSnapshot(
      updatedAt: DateTime(2026),
      asOf: '21.11.2026',
      source: 'TCMB',
      stale: false,
      gramFine: 5756.42,
      ounceTry: 0,
      usdTry: 0,
      eurTry: 0,
      types: const [],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          priceProvider.overrideWith((ref) async => price),
          intradayProvider.overrideWith((ref) async => const []),
          historyProvider.overrideWith((ref) async => const []),
        ],
        child: const HasgramApp(),
      ),
    );
    await tester.pump();
    expect(find.text('Cüzdanım'), findsOneWidget);
    expect(find.text('Hesapla'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
