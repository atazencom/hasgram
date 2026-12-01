import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/city_picker.dart';
import '../core/live_widgets.dart';
import '../core/widgets.dart';
import '../data/app_store.dart';

class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => PageFrame(
    title: 'Alış / Satış',
    child: ref
        .watch(priceProvider)
        .when(
          data: (p) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              LiveStatus(p.updatedAt),
              const SizedBox(height: 12),
              const CityBar(),
              const SizedBox(height: 14),
              if (p.market.isEmpty)
                const EmptyCard(
                  title: 'Piyasa fiyatı bekleniyor',
                  text:
                      'Alış ve satış fiyatları geldiğinde liste burada görünür.',
                  icon: Icons.currency_exchange,
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < p.market.length; i++) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.market[i].name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      p.city == null
                                          ? 'Makas %${trPercent.format(p.market[i].spreadPct)}'
                                          : !p.market[i].localSell
                                          ? 'Türkiye geneli'
                                          : p.market[i].localBuy
                                          ? 'İl fiyatı · makas %${trPercent.format(p.market[i].spreadPct)}'
                                          : 'İl fiyatı · alış Türkiye geneli',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  RollingMoney(
                                    p.market[i].sell,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 17,
                                    ),
                                  ),
                                  Text(
                                    'Alış ${trMoney.format(p.market[i].buy)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black45,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (i < p.market.length - 1) const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
              const LegalNote(),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Padding(
            padding: EdgeInsets.all(20),
            child: EmptyCard(
              title: 'Fiyatlara ulaşılamıyor',
              text: 'Bağlantınızı kontrol edip yeniden deneyin.',
            ),
          ),
        ),
  );
}
