import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/calculations.dart';
import '../core/city_picker.dart';
import '../core/live_widgets.dart';
import '../core/theme.dart';
import '../core/privacy.dart';
import '../core/widgets.dart';
import '../data/app_store.dart';
import '../data/models.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prices = ref.watch(priceProvider),
        holdings = ref.watch(holdingsProvider);
    final intraday =
        ref.watch(intradayProvider).valueOrNull ?? const <IntradayPoint>[];
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(intradayProvider);
          final _ = await ref.refresh(priceProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/brand/wordmark.png',
                  height: 24,
                  semanticLabel: 'Hasgram',
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Ayarlar',
                  onPressed: () => context.push('/ayarlar'),
                  icon: const Icon(Icons.tune),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Bugün Altın Kaç TL?',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            const CityBar(),
            const SizedBox(height: 12),
            prices.when(
              data: (p) {
                final total = holdings.fold<double>(
                  0,
                  (v, e) => v + e.amount * p.buyFor(e.type),
                );
                final grams = holdings.fold<double>(
                  0,
                  (v, e) =>
                      v + fineGrams(amount: e.amount, spec: specFor(e.type)),
                );
                final change =
                    p.types
                        .where((e) => e.key == 'gram')
                        .firstOrNull
                        ?.changePct ??
                    0;
                final budget = ref.watch(budgetProvider);
                final budgetSaved = ref
                    .watch(localStoreProvider)
                    .prefs
                    .containsKey('budget_v1');
                final cash = budget.monthlyLeft;
                final dayDelta = change == 0
                    ? 0.0
                    : total - total / (1 + change / 100);
                final byType = <String, double>{};
                for (final h in holdings) {
                  byType[h.type] = (byType[h.type] ?? 0) + h.amount;
                }
                return Column(
                  children: [
                    _WalletCard(
                      total: total + (budgetSaved && cash > 0 ? cash : 0),
                      gold: total,
                      grams: grams,
                      cash: cash,
                      hasBudget: budgetSaved && budget.income > 0,
                      change: change,
                      dayDelta: dayDelta,
                      byType: byType,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                      decoration: panel(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Gram Altın · Satış',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(width: 14),
                              Expanded(child: LiveStatus(p.updatedAt)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            child: RollingMoney(
                              p.sellFor('gram'),
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1.4,
                                color: AppColors.ink,
                                fontFamily: 'Outfit',
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          ChangePill(change),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 96,
                            child: Sparkline(
                              intraday.map((e) => e.value).toList(),
                              pulse: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Ticker(p.types),
                  ],
                );
              },
              loading: () => const SizedBox(
                height: 260,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => const EmptyCard(
                title: 'Fiyatlara ulaşılamıyor',
                text:
                    'Bağlantınızı kontrol edip aşağı kaydırarak yeniden deneyin.',
                icon: Icons.cloud_off_outlined,
              ),
            ),
            const SectionTitle('Fiyatlar'),
            prices.when(
              data: (p) => _prices(p, intraday),
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const SizedBox(),
            ),
            const SectionTitle('Araçlar'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _tool(context, 'Hedef', Icons.flag_outlined, '/hedef'),
                _tool(
                  context,
                  'Takı defteri',
                  Icons.menu_book_outlined,
                  '/dugun',
                ),
                _tool(context, 'Grafik', Icons.show_chart, '/grafik'),
                _tool(
                  context,
                  'Alış / Satış',
                  Icons.currency_exchange,
                  '/piyasa',
                ),
                _tool(
                  context,
                  'Fiyat alarmı',
                  Icons.notifications_outlined,
                  '/alarm',
                ),
                _tool(context, 'Zekât', Icons.calculate_outlined, '/zekat'),
                _tool(context, 'Ayarlar', Icons.tune, '/ayarlar'),
              ],
            ),
            const LegalNote(),
          ],
        ),
      ),
    );
  }

  Widget _prices(PriceSnapshot p, List<IntradayPoint> points) {
    final rows = <({String key, String name, double sell, double buy})>[
      (
        key: 'gram',
        name: 'Gram Altın',
        sell: p.sellFor('gram'),
        buy: p.buyFor('gram'),
      ),
      (
        key: 'ceyrek',
        name: 'Çeyrek Altın',
        sell: p.sellFor('ceyrek'),
        buy: p.buyFor('ceyrek'),
      ),
      (
        key: 'yarim',
        name: 'Yarım Altın',
        sell: p.sellFor('yarim'),
        buy: p.buyFor('yarim'),
      ),
      (
        key: 'tam',
        name: 'Tam Altın',
        sell: p.sellFor('tam'),
        buy: p.buyFor('tam'),
      ),
      (
        key: 'cumhuriyet',
        name: 'Cumhuriyet / Ata',
        sell: p.sellFor('cumhuriyet'),
        buy: p.buyFor('cumhuriyet'),
      ),
      (
        key: 'bilezik22',
        name: '22 Ayar Bilezik (g)',
        sell: p.sellFor('bilezik22'),
        buy: p.buyFor('bilezik22'),
      ),
      (
        key: 'gumus',
        name: 'Gram Gümüş',
        sell: p.sellFor('gumus'),
        buy: p.buyFor('gumus'),
      ),
      (key: 'usd', name: 'Dolar', sell: p.sellFor('usd'), buy: p.buyFor('usd')),
    ];
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            _PriceRow(
              rows[i].name,
              rows[i].sell,
              rows[i].buy,
              p.types
                      .where((e) => e.key == rows[i].key)
                      .firstOrNull
                      ?.changePct ??
                  0,
              points
                  .map(
                    (e) =>
                        e.value *
                        (rows[i].key == 'gram'
                            ? .995
                            : (p.types
                                      .where((t) => t.key == rows[i].key)
                                      .firstOrNull
                                      ?.hasGram ??
                                  .995)),
                  )
                  .toList(),
            ),
            if (i < rows.length - 1)
              const Divider(height: 1, indent: 20, endIndent: 20),
          ],
        ],
      ),
    );
  }

  Widget _tool(BuildContext c, String label, IconData icon, String path) =>
      SizedBox(
        width: (MediaQuery.sizeOf(c).width - 50) / 2,
        child: InkWell(
          onTap: () => c.push(path),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: panel(),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.soft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 19),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _Ticker extends StatefulWidget {
  const _Ticker(this.types);
  final List<PriceType> types;
  @override
  State<_Ticker> createState() => _TickerState();
}

class _TickerState extends State<_Ticker> {
  final controller = ScrollController();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  void _run() {
    if (!mounted || !controller.hasClients) return;
    final pos = controller.position;
    if (pos.maxScrollExtent <= 0) return;
    // Liste iki kez tekrarlanır; bir kopya boyu kayınca başa dönmek dikiş göstermez.
    final copy = (pos.maxScrollExtent + pos.viewportDimension + 20) / 2;
    final target = copy.clamp(0.0, pos.maxScrollExtent);
    final ms = ((target - controller.offset) / 28 * 1000).round(); // ~28 px/sn
    if (ms <= 0) return;
    controller
        .animateTo(
          target,
          duration: Duration(milliseconds: ms),
          curve: Curves.linear,
        )
        .then((_) {
          if (mounted && controller.hasClients) {
            controller.jumpTo(0);
            _run();
          }
        });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 38,
    child: ListView.separated(
      controller: controller,
      scrollDirection: Axis.horizontal,
      itemCount: widget.types.length * 2,
      separatorBuilder: (_, _) => const SizedBox(width: 20),
      itemBuilder: (_, i) {
        final t = widget.types[i % widget.types.length];
        return Center(
          child: Row(
            children: [
              Text(
                t.name,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                trMoney.format(t.hasValue),
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(width: 5),
              ChangePill(t.changePct),
            ],
          ),
        );
      },
    ),
  );
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(this.name, this.value, this.buy, this.change, this.spark);
  final String name;
  final double value, buy, change;
  final List<double> spark;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name),
                  Text(
                    'Alış ${trMoney.format(buy)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            RollingMoney(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            ChangePill(change),
            const Spacer(),
            SizedBox(width: 96, height: 34, child: Sparkline(spark)),
          ],
        ),
      ],
    ),
  );
}

class _WalletCard extends StatelessWidget {
  const _WalletCard({
    required this.total,
    required this.gold,
    required this.grams,
    required this.cash,
    required this.hasBudget,
    required this.change,
    required this.dayDelta,
    required this.byType,
  });
  final double total, gold, grams, cash, change, dayDelta;
  final bool hasBudget;
  final Map<String, double> byType;

  @override
  Widget build(BuildContext context) {
    final empty = byType.isEmpty && !hasBudget;
    final up = dayDelta >= 0;
    return InkWell(
      onTap: () => context.go('/altinlarim'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: panel(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Mark('Cüzdanım'),
                const Spacer(),
                const HideToggle(),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
            Private(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  const Text(
                    'Toplam Varlık',
                    style: TextStyle(color: AppColors.muted, fontSize: 13),
                  ),
                  FittedBox(
                    child: RollingMoney(
                      total,
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.6,
                        color: AppColors.ink,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ),
                  if (gold > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        ChangePill(change),
                        const SizedBox(width: 8),
                        Text(
                          '${up ? '+' : '−'}${trMoney.format(dayDelta.abs())} bugün',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (empty) ...[
                    const Text(
                      'Altınlarını ve aylık gelir-giderini ekle, toplam varlığını burada gör.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: () => context.go('/altinlarim'),
                      child: const Text('Altın Ekle'),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: _part(
                            'Altın',
                            trMoney.format(gold),
                            '${trNumber.format(double.parse(grams.toStringAsFixed(2)))} has gram',
                            AppColors.markYellow,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => context.go('/butce'),
                            child: _part(
                              'Nakit',
                              hasBudget ? trMoney.format(cash) : '—',
                              hasBudget ? 'Bu ay kalan' : 'Bütçe ekle',
                              AppColors.markGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (byType.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final e in byType.entries)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.soft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${trNumber.format(e.value)} ${specFor(e.key).byWeight ? 'gr' : 'adet'} ${specFor(e.key).name}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _part(String title, String value, String sub, Color mark) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.soft,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Mark(title, color: mark),
        const SizedBox(height: 8),
        FittedBox(
          child: Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        Text(
          sub,
          style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
      ],
    ),
  );
}
