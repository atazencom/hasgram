import 'package:hasgram/core/calculations.dart';
import 'package:hasgram/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('örnek bütçe sonuçları doğru hesaplanır', () {
    const budget = BudgetData.samples;
    expect(budget.income, 45000);
    expect(budget.expense, 30000);
    expect(budget.monthlyLeft, 15000);
    expect(budget.wishlistLeft, 107000);
    expect(budget.expenseRatio, closeTo(2 / 3, .0001));
    expect(budget.monthsToFinish, 8);
  });

  test('bütçeyi tam adet ve artan paraya böler', () {
    final r = purchasable(10000, 3200);
    expect(r.count, 3);
    expect(r.leftover, 400);
  });
  test('çeyrek has gram doğru', () {
    expect(specFor('ceyrek').fineGram, closeTo(1.603, 0.0001));
  });
  test('tür dönüşümü has gramı korur', () {
    final grams = convertCount(
      amount: 2,
      from: specFor('ceyrek'),
      to: specFor('gram'),
    );
    expect(grams, closeTo(3.2221, .001));
  });
  test('ayar dönüşümü', () {
    expect(karatToFine(10, .916), 9.16);
  });
  test('zekât nisabın altında sıfır', () {
    expect(zakatAmount(80, 5000), 0);
    expect(zakatAmount(100, 5000), 12500);
  });
  test('geçersiz fiyat güvenli sonuç verir', () {
    expect(purchasable(100, 0).count, 0);
  });
}
