import 'package:flutter_test/flutter_test.dart';
import 'package:hasgram/data/models.dart';

void main() {
  test('bütçe örnek verileri ve sonuçları doğru hesaplanır', () {
    const budget = BudgetData.samples;

    expect(budget.income, 45000);
    expect(budget.expense, 30000);
    expect(budget.monthlyLeft, 15000);
    expect(budget.wishlistLeft, 107000);
    expect(budget.expenseRatio, closeTo(2 / 3, .0001));
    expect(budget.monthsToFinish, 8);
  });

  test('alınan eşya kalan listeden düşer', () {
    final budget = BudgetData(
      incomes: BudgetData.samples.incomes,
      expenses: BudgetData.samples.expenses,
      wishlist: [
        BudgetData.samples.wishlist.first.copyWith(done: true),
        ...BudgetData.samples.wishlist.skip(1),
      ],
    );

    expect(budget.wishlistLeft, 69000);
    expect(budget.monthsToFinish, 5);
  });
}
