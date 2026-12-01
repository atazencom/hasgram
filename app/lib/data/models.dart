import '../core/calculations.dart';

double _number(Object? value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

class BudgetEntry {
  const BudgetEntry({
    required this.name,
    required this.amount,
    this.done = false,
  });
  final String name;
  final double amount;
  final bool done;

  BudgetEntry copyWith({String? name, double? amount, bool? done}) =>
      BudgetEntry(
        name: name ?? this.name,
        amount: amount ?? this.amount,
        done: done ?? this.done,
      );

  factory BudgetEntry.fromJson(Map<String, dynamic> j) => BudgetEntry(
    name: '${j['name'] ?? ''}',
    amount: _number(j['amount']),
    done: j['done'] == true,
  );
  Map<String, dynamic> toJson() => {
    'name': name,
    'amount': amount,
    'done': done,
  };
}

class BudgetData {
  const BudgetData({
    required this.incomes,
    required this.expenses,
    required this.wishlist,
  });
  final List<BudgetEntry> incomes, expenses, wishlist;

  static const samples = BudgetData(
    incomes: [BudgetEntry(name: 'Maaş', amount: 45000)],
    expenses: [
      BudgetEntry(name: 'Kira', amount: 15000),
      BudgetEntry(name: 'Faturalar', amount: 3500),
      BudgetEntry(name: 'Market', amount: 9000),
      BudgetEntry(name: 'Ulaşım', amount: 2500),
    ],
    wishlist: [
      BudgetEntry(name: 'Buzdolabı', amount: 38000),
      BudgetEntry(name: 'Çamaşır makinesi', amount: 24000),
      BudgetEntry(name: 'Koltuk takımı', amount: 45000),
    ],
  );

  double get income => incomes.fold(0, (v, e) => v + e.amount);
  double get expense => expenses.fold(0, (v, e) => v + e.amount);
  double get monthlyLeft => income - expense;
  double get wishlistLeft =>
      wishlist.where((e) => !e.done).fold(0, (v, e) => v + e.amount);
  double get expenseRatio => income > 0 ? expense / income : 0;
  int get monthsToFinish => monthlyLeft > 0 && wishlistLeft > 0
      ? (wishlistLeft / monthlyLeft).ceil()
      : 0;

  factory BudgetData.fromJson(Map<String, dynamic> j) {
    List<BudgetEntry> read(String key) => (j[key] as List? ?? const [])
        .whereType<Map>()
        .map((e) => BudgetEntry.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return BudgetData(
      incomes: read('incomes'),
      expenses: read('expenses'),
      wishlist: read('wishlist'),
    );
  }
  Map<String, dynamic> toJson() => {
    'incomes': incomes.map((e) => e.toJson()).toList(),
    'expenses': expenses.map((e) => e.toJson()).toList(),
    'wishlist': wishlist.map((e) => e.toJson()).toList(),
  };
}

double _changePercent(Map<String, dynamic> json) {
  final direct = json['change_pct'];
  if (direct != null) return _number(direct);
  final change = json['change'];
  if (change is Map) {
    return _number(change['dailyPercent'] ?? change['daily_percent']);
  }
  return 0;
}

class PriceType {
  const PriceType({
    required this.key,
    required this.name,
    required this.hasGram,
    required this.hasValue,
    this.changePct = 0,
    this.previousValue = 0,
  });
  final String key;
  final String name;
  final double hasGram;
  final double hasValue;
  final double changePct;
  final double previousValue;
  factory PriceType.fromJson(Map<String, dynamic> j) => PriceType(
    key: '${j['key']}',
    name: '${j['name']}',
    hasGram: _number(j['has_gram']),
    hasValue: _number(j['has_value']),
    changePct: _changePercent(j),
    previousValue: _number(j['prev_value']),
  );
  Map<String, dynamic> toJson() => {
    'key': key,
    'name': name,
    'has_gram': hasGram,
    'has_value': hasValue,
    'change_pct': changePct,
    'prev_value': previousValue,
  };
}

class HistoryPoint {
  const HistoryPoint(this.date, this.value);
  final DateTime date;
  final double value;
  factory HistoryPoint.fromJson(Map<String, dynamic> j) => HistoryPoint(
    DateTime.tryParse('${j['date'] ?? j['tarih'] ?? j['as_of']}') ??
        DateTime(2000),
    _number(j['value'] ?? j['gram_has'] ?? j['fiyat']),
  );
  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'value': value,
  };
}

class IntradayPoint {
  const IntradayPoint(this.time, this.value);
  final DateTime time;
  final double value;
  factory IntradayPoint.fromJson(Map<String, dynamic> j) => IntradayPoint(
    DateTime.tryParse('${j['time']}') ?? DateTime(2000),
    _number(j['gram_has']),
  );
}

class MarketQuote {
  const MarketQuote({
    required this.key,
    required this.name,
    required this.unit,
    required this.buy,
    required this.sell,
    this.localSell = false,
    this.localBuy = false,
  });
  final String key, name, unit;
  final double buy, sell;

  /// İl kuyumcu fiyatı seçiliyken bu satırın satış/alış değeri o ilden mi geliyor.
  final bool localSell, localBuy;
  double get spreadPct => sell > 0 ? (sell - buy) / sell * 100 : 0;
  factory MarketQuote.fromJson(Map<String, dynamic> j) => MarketQuote(
    key: '${j['key']}',
    name: '${j['name']}',
    unit: '${j['unit'] ?? ''}',
    buy: _number(j['alis']),
    sell: _number(j['satis']),
  );
  Map<String, dynamic> toJson() => {
    'key': key,
    'name': name,
    'unit': unit,
    'alis': buy,
    'satis': sell,
  };
}

class PriceSnapshot {
  const PriceSnapshot({
    required this.updatedAt,
    required this.asOf,
    required this.source,
    required this.stale,
    required this.gramFine,
    required this.ounceTry,
    required this.usdTry,
    required this.eurTry,
    required this.types,
    this.market = const [],
    this.silverGram = 0,
    this.history = const [],
    this.city,
  });
  final DateTime updatedAt;
  final String asOf;
  final String source;
  final bool stale;
  final double gramFine, ounceTry, usdTry, eurTry;
  final List<PriceType> types;
  final List<MarketQuote> market;
  final double silverGram;
  final List<HistoryPoint> history;

  /// Seçili ilin fiyatı uygulandıysa il bilgisi (yoksa Türkiye geneli).
  final CityPrices? city;

  /// İl kuyumcu fiyatlarını, o ilde olan ürünlerde genel piyasa satırlarının yerine koyar.
  PriceSnapshot withCity(CityPrices? c) {
    if (c == null || c.prices.isEmpty) return this;
    return PriceSnapshot(
      updatedAt: updatedAt,
      asOf: asOf,
      source: source,
      stale: stale,
      gramFine: gramFine,
      ounceTry: ounceTry,
      usdTry: usdTry,
      eurTry: eurTry,
      types: types,
      market: market.map((m) {
        final f = c.prices[m.key];
        if (f == null || f.sell <= 0) return m;
        return MarketQuote(
          key: m.key,
          name: m.name,
          unit: m.unit,
          buy: f.buy > 0 ? f.buy : m.buy,
          sell: f.sell,
          localSell: true,
          localBuy: f.buy > 0,
        );
      }).toList(),
      silverGram: silverGram,
      history: history,
      city: c,
    );
  }

  factory PriceSnapshot.fromJson(Map<String, dynamic> j) {
    final historyRaw = j['history'] ?? j['gecmis'] ?? const [];
    return PriceSnapshot(
      updatedAt: DateTime.tryParse('${j['updated_at']}') ?? DateTime.now(),
      asOf: '${j['as_of'] ?? ''}',
      source: '${j['source'] ?? 'TCMB'}',
      stale: j['stale'] == true,
      gramFine: _number(j['gram_has']),
      ounceTry: _number(j['ons_try']),
      usdTry: _number(j['usd_try']),
      eurTry: _number(j['eur_try']),
      types: (j['types'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => PriceType.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      market: (j['piyasa'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => MarketQuote.fromJson(Map<String, dynamic>.from(e)))
          .where((e) => e.buy > 0 && e.sell > 0)
          .toList(),
      silverGram: _number(j['gumus_gram']),
      history: (historyRaw as List? ?? const [])
          .whereType<Map>()
          .map((e) => HistoryPoint.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
  Map<String, dynamic> toJson() => {
    'updated_at': updatedAt.toIso8601String(),
    'as_of': asOf,
    'source': source,
    'stale': stale,
    'gram_has': gramFine,
    'ons_try': ounceTry,
    'usd_try': usdTry,
    'eur_try': eurTry,
    'types': types.map((e) => e.toJson()).toList(),
    'piyasa': market.map((e) => e.toJson()).toList(),
    'gumus_gram': silverGram,
    'history': history.map((e) => e.toJson()).toList(),
  };
  String _marketKey(String key) => switch (key) {
    'cumhuriyet' => 'ata',
    _ => key,
  };
  MarketQuote? quoteFor(String key) =>
      market.where((e) => e.key == _marketKey(key)).firstOrNull;
  double sellFor(String key) {
    final quote = quoteFor(key);
    if (quote != null) return quote.sell;
    if (key == 'gumus') return silverGram;
    return _fallback(key);
  }

  double buyFor(String key) {
    final quote = quoteFor(key);
    if (quote != null) return quote.buy;
    if (key == 'gumus') return silverGram;
    return _fallback(key);
  }

  double _fallback(String key) => switch (key) {
    'has' => gramFine,
    'usd' => usdTry,
    'eur' => eurTry,
    'ons_usd' || 'ons' => ounceTry,
    'gbp' || 'chf' || 'sar' => 0,
    _ => priceFor(key),
  };
  double priceFor(String key) =>
      types.where((e) => e.key == key).map((e) => e.hasValue).firstOrNull ??
      switch (key) {
        'gumus' => silverGram,
        'usd' => usdTry,
        'eur' => eurTry,
        'gbp' =>
          market.where((e) => e.key == 'gbp').map((e) => e.sell).firstOrNull ??
              0,
        'gram' => gramFine * specFor('gram').fineGram,
        _ => gramFine * specFor(key).fineGram,
      };
}

class Holding {
  const Holding({
    required this.id,
    required this.type,
    required this.amount,
    this.date,
    this.purchasePrice,
    this.note = '',
  });
  final String id, type, note;
  final double amount;
  final DateTime? date;
  final double? purchasePrice;
  factory Holding.fromJson(Map<String, dynamic> j) => Holding(
    id: '${j['id']}',
    type: '${j['type']}',
    amount: _number(j['amount']),
    date: DateTime.tryParse('${j['date']}'),
    purchasePrice: j['purchasePrice'] == null
        ? null
        : _number(j['purchasePrice']),
    note: '${j['note'] ?? ''}',
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'amount': amount,
    'date': date?.toIso8601String(),
    'purchasePrice': purchasePrice,
    'note': note,
  };
}

class GiftEntry {
  const GiftEntry({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
  });
  final String id, name, type;
  final double amount;
  factory GiftEntry.fromJson(Map<String, dynamic> j) => GiftEntry(
    id: '${j['id']}',
    name: '${j['name']}',
    type: '${j['type']}',
    amount: _number(j['amount']),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'amount': amount,
  };
}

class CityQuote {
  const CityQuote(this.buy, this.sell);
  final double buy, sell;
}

/// /api/il.php yanıtındaki bir ilin fiyatları.
class CityPrices {
  const CityPrices({
    required this.slug,
    required this.name,
    required this.kind,
    required this.updatedAt,
    required this.old,
    required this.prices,
  });
  final String slug, name;

  /// 'oda' (kuyumcular odası/derneği) ya da 'piyasa'.
  final String kind;
  final DateTime updatedAt;
  final bool old;
  final Map<String, CityQuote> prices;

  String get label =>
      kind == 'oda' ? '$name kuyumcu fiyatı' : '$name piyasa fiyatı';

  factory CityPrices.fromJson(String slug, Map<String, dynamic> j) {
    final f = Map<String, dynamic>.from(j['fiyatlar'] as Map? ?? const {});
    return CityPrices(
      slug: slug,
      name: '${j['il'] ?? slug}',
      kind: '${j['tur'] ?? 'oda'}',
      updatedAt:
          DateTime.tryParse('${j['guncelleme']}')?.toLocal() ?? DateTime.now(),
      old: j['eski'] == true,
      prices: f.map((k, v) {
        final m = Map<String, dynamic>.from(v as Map);
        return MapEntry(k, CityQuote(_number(m['alis']), _number(m['satis'])));
      })..removeWhere((_, v) => v.sell <= 0),
    );
  }
}
