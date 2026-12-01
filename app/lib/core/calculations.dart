class GoldSpec {
  const GoldSpec(
    this.key,
    this.name,
    this.grossGram,
    this.millesimal, {
    this.byWeight = false,
  });
  final String key;
  final String name;
  final double grossGram;
  final double millesimal;
  final bool byWeight;
  double get fineGram => grossGram * millesimal;
}

const goldSpecs = <GoldSpec>[
  GoldSpec('gram', 'Gram Altın', 1, .995, byWeight: true),
  GoldSpec('ceyrek', 'Çeyrek Altın', 1.75, .916),
  GoldSpec('yarim', 'Yarım Altın', 3.5, .916),
  GoldSpec('tam', 'Tam Altın', 7, .916),
  GoldSpec('cumhuriyet', 'Cumhuriyet / Ata', 7.216, .916),
  GoldSpec('resat', 'Reşat Altın', 7.216, .916),
  GoldSpec('gremse', 'Gremse', 18.04, .916),
  GoldSpec('bilezik22', '22 Ayar Bilezik', 1, .916, byWeight: true),
  GoldSpec('ayar18', '18 Ayar Altın', 1, .750, byWeight: true),
  GoldSpec('ayar14', '14 Ayar Altın', 1, .585, byWeight: true),
  GoldSpec('gumus', 'Gram Gümüş', 1, 1, byWeight: true),
];

GoldSpec specFor(String key) => goldSpecs.firstWhere((e) => e.key == key);

class PurchaseResult {
  const PurchaseResult(this.count, this.leftover);
  final int count;
  final double leftover;
}

PurchaseResult purchasable(double budget, double unitPrice) {
  if (budget <= 0 || unitPrice <= 0) {
    return PurchaseResult(0, budget < 0 ? 0 : budget);
  }
  final count = (budget / unitPrice).floor();
  return PurchaseResult(count, budget - count * unitPrice);
}

double fineValue({
  required double amount,
  required GoldSpec spec,
  required double gramFinePrice,
}) => amount * spec.fineGram * gramFinePrice;

double fineGrams({required double amount, required GoldSpec spec}) =>
    amount * spec.fineGram;

double convertCount({
  required double amount,
  required GoldSpec from,
  required GoldSpec to,
}) => fineGrams(amount: amount, spec: from) / to.fineGram;

double karatToFine(double grossGram, double millesimal) =>
    grossGram * millesimal;

double zakatAmount(
  double fineGram,
  double gramFinePrice, {
  double threshold = 80.18,
}) => fineGram >= threshold ? fineGram * gramFinePrice * .025 : 0;

double profitLoss(double currentValue, double purchaseValue) =>
    currentValue - purchaseValue;

int monthsToGoal(double monthlyAmount, double targetValue) =>
    monthlyAmount > 0 && targetValue > 0
    ? (targetValue / monthlyAmount).ceil()
    : 0;

double jewelryValue(double grams, double buyPerFineGram, double purity) =>
    grams * purity * buyPerFineGram;

double jewelryCost(
  double grams,
  double sellPerFineGram,
  double purity,
  double workmanshipPct,
) => grams * purity * sellPerFineGram * (1 + workmanshipPct / 100);
