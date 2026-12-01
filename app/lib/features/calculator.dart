import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/calculations.dart';
import '../core/city_picker.dart';
import '../core/widgets.dart';
import '../data/app_store.dart';
import '../data/models.dart';

class CalculatorScreen extends ConsumerWidget {
  const CalculatorScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => DefaultTabController(
    length: 8,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Hesapla'),
        bottom: const TabBar(
          isScrollable: true,
          tabs: [
            Tab(text: 'Param'),
            Tab(text: 'Değer'),
            Tab(text: 'Dönüştür'),
            Tab(text: 'Sepet'),
            Tab(text: 'Kâr / zarar'),
            Tab(text: 'Birikim'),
            Tab(text: 'Bilezik'),
            Tab(text: 'Döviz'),
          ],
        ),
      ),
      body: ref
          .watch(priceProvider)
          .when(
            data: (p) => Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 10, 16, 2),
                  child: CityBar(dense: true),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _Budget(p),
                      _Worth(p),
                      _Convert(),
                      _Basket(p),
                      _Profit(p),
                      _Saving(p),
                      _Jewelry(p),
                      _Currency(p),
                    ],
                  ),
                ),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => const Padding(
              padding: EdgeInsets.all(20),
              child: EmptyCard(
                title: 'Fiyat gerekli',
                text:
                    'Hesaplama için güncel ya da önbellekteki fiyatlara ulaşılamadı.',
              ),
            ),
          ),
    ),
  );
}

class _Budget extends StatefulWidget {
  const _Budget(this.p);
  final PriceSnapshot p;
  @override
  State<_Budget> createState() => _BudgetState();
}

class _BudgetState extends State<_Budget> {
  final c = TextEditingController(text: '100000');
  @override
  Widget build(BuildContext context) {
    final amount = parseTr(c.text);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        BigInput(
          controller: c,
          suffix: 'TL',
          onTap: () async {
            final v = await showNumberPad(context, c.text);
            if (v != null) setState(() => c.text = v);
          },
        ),
        const SectionTitle('Alınabilecek miktar'),
        for (final s in goldSpecs.where((e) => !e.byWeight).take(4))
          Builder(
            builder: (_) {
              final r = purchasable(amount, widget.p.sellFor(s.key));
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                title: Text(s.name),
                trailing: Text(
                  '${r.count} adet\n${trMoney.format(r.leftover)} artar',
                  textAlign: TextAlign.right,
                ),
              );
            },
          ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 6),
          title: const Text('Gram Altın'),
          trailing: Text(
            '${(amount / widget.p.sellFor('gram')).toStringAsFixed(2)} gram',
          ),
        ),
        const LegalNote(),
      ],
    );
  }
}

class _Worth extends StatefulWidget {
  const _Worth(this.p);
  final PriceSnapshot p;
  @override
  State<_Worth> createState() => _WorthState();
}

class _WorthState extends State<_Worth> {
  String type = 'ceyrek';
  final c = TextEditingController(text: '1');
  @override
  Widget build(BuildContext context) {
    final total = parseTr(c.text) * widget.p.buyFor(type);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        DropdownButtonFormField(
          initialValue: type,
          items: goldSpecs
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.name)))
              .toList(),
          onChanged: (v) => setState(() => type = v!),
        ),
        const SizedBox(height: 14),
        BigInput(
          controller: c,
          suffix: specFor(type).byWeight ? 'gram' : 'adet',
          onTap: () async {
            final v = await showNumberPad(context, c.text);
            if (v != null) setState(() => c.text = v);
          },
        ),
        const SizedBox(height: 24),
        HeroCard(
          label: 'Yaklaşık değer',
          value: trMoney.format(total),
          detail:
              '${fineGrams(amount: parseTr(c.text), spec: specFor(type)).toStringAsFixed(3)} has gram',
        ),
        const LegalNote(),
      ],
    );
  }
}

class _Convert extends StatefulWidget {
  @override
  State<_Convert> createState() => _ConvertState();
}

class _ConvertState extends State<_Convert> {
  String from = 'ceyrek', to = 'gram';
  final c = TextEditingController(text: '1');
  @override
  Widget build(BuildContext context) {
    final result = convertCount(
      amount: parseTr(c.text),
      from: specFor(from),
      to: specFor(to),
    );
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        BigInput(
          controller: c,
          suffix: 'adet',
          onTap: () async {
            final v = await showNumberPad(context, c.text);
            if (v != null) setState(() => c.text = v);
          },
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField(
                initialValue: from,
                items: goldSpecs
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.name)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => from = v!),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(10),
              child: Icon(Icons.arrow_forward),
            ),
            Expanded(
              child: DropdownButtonFormField(
                initialValue: to,
                items: goldSpecs
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.name)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => to = v!),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        HeroCard(
          label: 'Has altın karşılığı',
          value: result.toStringAsFixed(3),
          detail: specFor(to).byWeight ? 'gram' : 'adet ${specFor(to).name}',
        ),
        const LegalNote(),
      ],
    );
  }
}

class _Basket extends StatefulWidget {
  const _Basket(this.p);
  final PriceSnapshot p;
  @override
  State<_Basket> createState() => _BasketState();
}

class _BasketState extends State<_Basket> {
  final amounts = <String, double>{};
  @override
  Widget build(BuildContext context) {
    final total = amounts.entries.fold<double>(
      0,
      (v, e) => v + e.value * widget.p.buyFor(e.key),
    );
    final fine = amounts.entries.fold<double>(
      0,
      (v, e) => v + fineGrams(amount: e.value, spec: specFor(e.key)),
    );
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        HeroCard(
          label: 'Sepet toplamı',
          value: trMoney.format(total),
          detail: '${fine.toStringAsFixed(3)} has gram',
        ),
        const SectionTitle('Karışık sepet'),
        for (final s in goldSpecs.take(8))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextField(
              key: ValueKey(s.key),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: s.name,
                suffixText: s.byWeight ? 'gram' : 'adet',
              ),
              onChanged: (v) => setState(() => amounts[s.key] = parseTr(v)),
            ),
          ),
        const LegalNote(),
      ],
    );
  }
}

class _Profit extends StatefulWidget {
  const _Profit(this.p);
  final PriceSnapshot p;
  @override
  State<_Profit> createState() => _ProfitState();
}

class _ProfitState extends State<_Profit> {
  String type = 'gram';
  final qty = TextEditingController(text: '1');
  final paid = TextEditingController(text: '5000');
  @override
  Widget build(BuildContext context) {
    final now = parseTr(qty.text) * widget.p.buyFor(type),
        cost = parseTr(paid.text),
        diff = now - cost;
    final pct = cost > 0 ? diff / cost * 100 : 0.0;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        DropdownButtonFormField(
          initialValue: type,
          items: goldSpecs
              .map((s) => DropdownMenuItem(value: s.key, child: Text(s.name)))
              .toList(),
          onChanged: (v) => setState(() => type = v!),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: qty,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Miktar'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: paid,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Ödenen toplam',
            suffixText: 'TL',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        HeroCard(
          label: 'Bugünkü bozdurma değeri',
          value: trMoney.format(now),
          detail:
              '${diff >= 0 ? '+' : '−'}${trMoney.format(diff.abs())} · ${pct >= 0 ? '+' : '−'}%${pct.abs().toStringAsFixed(2)}',
        ),
        const LegalNote(),
      ],
    );
  }
}

class _Saving extends StatefulWidget {
  const _Saving(this.p);
  final PriceSnapshot p;
  @override
  State<_Saving> createState() => _SavingState();
}

class _SavingState extends State<_Saving> {
  final monthly = TextEditingController(text: '10000'),
      target = TextEditingController(text: '10'),
      have = TextEditingController(text: '0');
  @override
  Widget build(BuildContext context) {
    final price = widget.p.sellFor('ceyrek'),
        total = parseTr(target.text) * price,
        left = (total - parseTr(have.text))
            .clamp(0, double.infinity)
            .toDouble();
    final months = monthsToGoal(parseTr(monthly.text), left);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: target,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Hedef çeyrek',
            suffixText: 'adet',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: have,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Mevcut birikim',
            suffixText: 'TL',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: monthly,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Aylık birikim',
            suffixText: 'TL',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        HeroCard(
          label: 'Tahmini süre',
          value: left <= 0
              ? 'Hazır'
              : months == 0
              ? '—'
              : '$months ay',
          detail:
              'Hedef ${trMoney.format(total)} · ayda ${(parseTr(monthly.text) / price).toStringAsFixed(2)} çeyrek',
        ),
        const LegalNote(),
      ],
    );
  }
}

class _Jewelry extends StatefulWidget {
  const _Jewelry(this.p);
  final PriceSnapshot p;
  @override
  State<_Jewelry> createState() => _JewelryState();
}

class _JewelryState extends State<_Jewelry> {
  String type = 'bilezik22';
  final grams = TextEditingController(text: '10'),
      labor = TextEditingController(text: '8');
  @override
  Widget build(BuildContext context) {
    final g = parseTr(grams.text),
        base = g * widget.p.sellFor(type),
        workmanship = base * parseTr(labor.text) / 100;
    final cash = g * widget.p.buyFor(type);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        DropdownButtonFormField(
          initialValue: type,
          items: goldSpecs
              .where(
                (s) => const ['bilezik22', 'ayar18', 'ayar14'].contains(s.key),
              )
              .map((s) => DropdownMenuItem(value: s.key, child: Text(s.name)))
              .toList(),
          onChanged: (v) => setState(() => type = v!),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: grams,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Gram'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: labor,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'İşçilik',
            suffixText: '%',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        HeroCard(
          label: 'Alım maliyeti',
          value: trMoney.format(base + workmanship),
          detail:
              'Altın ${trMoney.format(base)} · işçilik ${trMoney.format(workmanship)}\nBozdurma ${trMoney.format(cash)}',
        ),
        const LegalNote(),
      ],
    );
  }
}

class _Currency extends StatefulWidget {
  const _Currency(this.p);
  final PriceSnapshot p;
  @override
  State<_Currency> createState() => _CurrencyState();
}

class _CurrencyState extends State<_Currency> {
  String currency = 'usd';
  final amount = TextEditingController(text: '1000');
  @override
  Widget build(BuildContext context) {
    final rate = widget.p.buyFor(currency), tl = parseTr(amount.text) * rate;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        DropdownButtonFormField(
          initialValue: currency,
          items: const [
            DropdownMenuItem(value: 'usd', child: Text('Dolar')),
            DropdownMenuItem(value: 'eur', child: Text('Euro')),
            DropdownMenuItem(value: 'gbp', child: Text('Sterlin')),
          ],
          onChanged: (v) => setState(() => currency = v!),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: amount,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Döviz miktarı'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        HeroCard(
          label: 'TL karşılığı',
          value: trMoney.format(tl),
          detail:
              '${(tl / widget.p.sellFor('gram')).toStringAsFixed(2)} g gram altın · ${(tl / widget.p.sellFor('ceyrek')).floor()} çeyrek',
        ),
        const LegalNote(),
      ],
    );
  }
}
