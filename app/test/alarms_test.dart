import 'package:flutter_test/flutter_test.dart';
import 'package:hasgram/core/alarms.dart';
import 'package:hasgram/data/models.dart';

PriceSnapshot _snap(double gram) => PriceSnapshot.fromJson({
  'updated_at': '2026-11-22T10:00:00+03:00',
  'gram_has': gram,
  'piyasa': [
    {'key': 'gram', 'name': 'Gram Altın', 'alis': gram - 50, 'satis': gram},
  ],
});

void main() {
  final now = DateTime(2026, 11, 22);
  test('üstüne alarmı hedefe gelince bir kez çalar', () {
    final list = [
      const PriceAlarm(id: '1', key: 'gram', above: true, target: 5800),
    ];
    expect(evaluateAlarms(list, _snap(5790), now).fired, isEmpty);
    final r = evaluateAlarms(list, _snap(5810), now);
    expect(r.fired.single.id, '1');
    expect(r.updated.single.active, isFalse);
    expect(evaluateAlarms(r.updated, _snap(5900), now).fired, isEmpty);
  });

  test('altına alarmı düşüşte çalar, kapalı alarm çalmaz', () {
    final list = [
      const PriceAlarm(id: 'a', key: 'gram', above: false, target: 5700),
      const PriceAlarm(
        id: 'b',
        key: 'gram',
        above: false,
        target: 5700,
        active: false,
      ),
    ];
    final r = evaluateAlarms(list, _snap(5650), now);
    expect(r.fired.map((e) => e.id), ['a']);
  });

  test('alarm json gidiş-dönüş', () {
    const a = PriceAlarm(id: 'x', key: 'ceyrek', above: true, target: 9500);
    final b = PriceAlarm.fromJson(a.toJson());
    expect(
      [b.id, b.key, b.above, b.target, b.active],
      ['x', 'ceyrek', true, 9500, true],
    );
  });
}
