import 'package:flutter_test/flutter_test.dart';
import 'package:hasgram/core/city_picker.dart';
import 'package:hasgram/data/models.dart';

void main() {
  test('il fiyatı yalnız ildeki ürünlerde genel fiyatın yerine geçer', () {
    final p = PriceSnapshot.fromJson({
      'gram_has': 6000,
      'piyasa': [
        {'key': 'ceyrek', 'name': 'Çeyrek', 'alis': 9800, 'satis': 10200},
        {'key': 'gram', 'name': 'Gram', 'alis': 5950, 'satis': 6100},
        {'key': 'tam', 'name': 'Tam', 'alis': 39000, 'satis': 40500},
      ],
    });
    final c = CityPrices.fromJson('malatya', {
      'il': 'Malatya',
      'tur': 'oda',
      'guncelleme': '2026-11-30T13:00:00+03:00',
      'fiyatlar': {
        'ceyrek': {'alis': 9690, 'satis': 10110},
        'gram': {'alis': null, 'satis': 6080},
      },
    });
    final m = p.withCity(c);
    expect(m.city!.label, 'Malatya kuyumcu fiyatı');
    expect(m.sellFor('ceyrek'), 10110);
    expect(m.buyFor('ceyrek'), 9690);
    expect(m.sellFor('gram'), 6080);
    expect(m.buyFor('gram'), 5950); // ilde alış yok: genel alış
    expect(m.quoteFor('gram')!.localBuy, false);
    expect(m.sellFor('tam'), 40500); // ilde yok: genel
    expect(p.withCity(null).city, isNull);
  });

  test('konumdan en yakın il', () {
    expect(nearestIl(41.01, 28.97), 'istanbul');
    expect(nearestIl(38.35, 38.31), 'malatya');
    expect(nearestIl(36.90, 30.70), 'antalya');
    expect(nearestIl(39.84, 33.51), 'kirikkale');
  });
}
