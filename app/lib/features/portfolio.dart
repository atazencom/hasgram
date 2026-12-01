import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/calculations.dart';
import '../core/widgets.dart';
import '../core/privacy.dart';
import '../data/app_store.dart';
import '../data/models.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(holdingsProvider);
    final p = ref.watch(priceProvider).valueOrNull;
    final total = p == null
        ? 0
        : list.fold<double>(0, (v, e) => v + e.amount * p.buyFor(e.type));
    final paid = list.fold<double>(0, (v, e) => v + (e.purchasePrice ?? 0));
    return PageFrame(
      title: 'Altınlarım',
      action: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HideToggle(),
          IconButton(
            onPressed: () => _add(context, ref),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        children: [
          Private(
            child: HeroCard(
              label: 'Portföy Değeri',
              value: trMoney.format(total),
              detail: paid > 0
                  ? 'Alışa göre fark: ${trMoney.format(total - paid)}'
                  : '${list.length} kayıt',
            ),
          ),
          const SectionTitle('Kayıtlar'),
          if (list.isEmpty)
            const EmptyCard(
              title: 'Henüz altın eklenmedi',
              text: 'Tür, adet veya gram bilgisiyle ilk kaydınızı ekleyin.',
              icon: Icons.account_balance_wallet_outlined,
            )
          else
            for (final h in list)
              Dismissible(
                key: ValueKey(h.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) =>
                    ref.read(holdingsProvider.notifier).remove(h.id),
                background: Container(
                  color: Colors.redAccent,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.all(20),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                child: Private(
                  child: Card(
                    child: ListTile(
                      title: Text(specFor(h.type).name),
                      subtitle: Text(
                        '${trNumber.format(h.amount)} ${specFor(h.type).byWeight ? 'gram' : 'adet'}${h.note.isEmpty ? '' : ' · ${h.note}'}',
                      ),
                      trailing: Text(
                        p == null
                            ? '—'
                            : trMoney.format(h.amount * p.buyFor(h.type)),
                      ),
                    ),
                  ),
                ),
              ),
          const LegalNote(),
        ],
      ),
    );
  }

  Future<void> _add(BuildContext c, WidgetRef ref) async {
    String type = 'ceyrek';
    final amount = TextEditingController(text: '1'),
        price = TextEditingController(),
        note = TextEditingController();
    await showModalBottomSheet<void>(
      context: c,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(ctx).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Altın ekle', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            DropdownButtonFormField(
              initialValue: type,
              items: goldSpecs
                  .map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.name)),
                  )
                  .toList(),
              onChanged: (v) => type = v!,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Adet / gram'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Toplam alış fiyatı (isteğe bağlı)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: note,
              decoration: const InputDecoration(
                labelText: 'Not (ör. düğün takısı)',
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (parseTr(amount.text) > 0) {
                    ref
                        .read(holdingsProvider.notifier)
                        .add(
                          Holding(
                            id: DateTime.now().microsecondsSinceEpoch
                                .toString(),
                            type: type,
                            amount: parseTr(amount.text),
                            date: DateTime.now(),
                            purchasePrice: price.text.isEmpty
                                ? null
                                : parseTr(price.text),
                            note: note.text.trim(),
                          ),
                        );
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
