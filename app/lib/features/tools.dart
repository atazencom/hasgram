import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/calculations.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../core/privacy.dart';
import '../core/alarms.dart';
import '../core/live_widgets.dart';
import '../data/app_store.dart';
import '../data/models.dart';

class GoalScreen extends ConsumerStatefulWidget {
  const GoalScreen({super.key});
  @override
  ConsumerState<GoalScreen> createState() => _GoalState();
}

class _GoalState extends ConsumerState<GoalScreen> {
  final target = TextEditingController(text: '10');
  String type = 'ceyrek';
  @override
  Widget build(BuildContext context) {
    final list = ref.watch(holdingsProvider);
    final have = list
        .where((e) => e.type == type)
        .fold<double>(0, (v, e) => v + e.amount);
    final wanted = math.max(parseTr(target.text), .001).toDouble();
    final progress = (have / wanted).clamp(0.0, 1.0);
    final p = ref.watch(priceProvider).valueOrNull;
    return PageFrame(
      title: 'Hedef',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          HeroCard(
            label: 'Düğün birikimi',
            value: '%${(progress * 100).round()}',
            detail:
                '${have.toStringAsFixed(1)} / ${wanted.toStringAsFixed(1)} ${specFor(type).name}',
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            borderRadius: BorderRadius.circular(12),
            color: AppColors.ink,
            backgroundColor: Colors.white,
          ),
          const SectionTitle('Hedefi düzenle'),
          DropdownButtonFormField(
            initialValue: type,
            items: goldSpecs
                .map((e) => DropdownMenuItem(value: e.key, child: Text(e.name)))
                .toList(),
            onChanged: (v) => setState(() => type = v!),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: target,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Hedef miktarı'),
          ),
          if (p != null)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Text(
                'Hedefe kalan: ${trMoney.format(math.max(0, wanted - have) * p.priceFor(type))}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          const LegalNote(),
        ],
      ),
    );
  }
}

class WeddingScreen extends ConsumerWidget {
  const WeddingScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gifts = ref.watch(giftsProvider);
    final p = ref.watch(priceProvider).valueOrNull;
    final grams = gifts.fold<double>(
      0,
      (v, e) => v + fineGrams(amount: e.amount, spec: specFor(e.type)),
    );
    return PageFrame(
      title: 'Düğün takı defteri',
      action: IconButton(
        icon: const Icon(Icons.share_outlined),
        onPressed: gifts.isEmpty
            ? null
            : () => SharePlus.instance.share(
                ShareParams(
                  text: _csv(gifts),
                  subject: 'Düğün takı defteri.csv',
                ),
              ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          HeroCard(
            label: 'Toplam takı',
            value: '${grams.toStringAsFixed(2)} g',
            detail: p == null
                ? 'Has altın'
                : trMoney.format(grams * p.gramFine),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _add(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Takı ekle'),
            ),
          ),
          const SectionTitle('Kayıtlar'),
          if (gifts.isEmpty)
            const EmptyCard(
              title: 'Defter boş',
              text: 'Kim ne taktı bilgisini yerel olarak kaydedin.',
              icon: Icons.menu_book_outlined,
            )
          else
            for (final e in gifts)
              Card(
                child: ListTile(
                  title: Text(e.name),
                  subtitle: Text('${e.amount} ${specFor(e.type).name}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () =>
                        ref.read(giftsProvider.notifier).remove(e.id),
                  ),
                ),
              ),
          const LegalNote(),
        ],
      ),
    );
  }

  static String _csv(List<GiftEntry> entries) =>
      'Ad,Tür,Miktar\n${entries.map((e) => '"${e.name.replaceAll('"', '""')}","${specFor(e.type).name}",${e.amount}').join('\n')}';
  Future<void> _add(BuildContext c, WidgetRef ref) async {
    final name = TextEditingController(),
        amount = TextEditingController(text: '1');
    String type = 'ceyrek';
    await showModalBottomSheet<void>(
      context: c,
      isScrollControlled: true,
      builder: (x) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(x).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Ad soyad'),
            ),
            const SizedBox(height: 10),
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
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (name.text.trim().isNotEmpty && parseTr(amount.text) > 0) {
                    ref
                        .read(giftsProvider.notifier)
                        .add(
                          GiftEntry(
                            id: DateTime.now().microsecondsSinceEpoch
                                .toString(),
                            name: name.text.trim(),
                            type: type,
                            amount: parseTr(amount.text),
                          ),
                        );
                    Navigator.pop(x);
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

class ChartScreen extends ConsumerStatefulWidget {
  const ChartScreen({super.key});
  @override
  ConsumerState<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends ConsumerState<ChartScreen> {
  String range = '1g';
  int? selected;
  @override
  Widget build(BuildContext context) {
    final points =
        ref.watch(seriesProvider(range)).valueOrNull ?? const <IntradayPoint>[];
    final values = points.map((e) => e.value).toList();
    final shown = selected != null && selected! < values.length
        ? values[selected!]
        : values.lastOrNull;
    return PageFrame(
      title: 'Fiyat grafiği',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Gram altın', style: TextStyle(color: AppColors.muted)),
          Text(
            shown == null ? '—' : trMoney.format(shown),
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 16),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: '1g', label: Text('1G')),
              ButtonSegment(value: '1h', label: Text('1H')),
              ButtonSegment(value: '1a', label: Text('1A')),
              ButtonSegment(value: '3a', label: Text('3A')),
              ButtonSegment(value: '1y', label: Text('1Y')),
            ],
            selected: {range},
            onSelectionChanged: (v) => setState(() {
              range = v.first;
              selected = null;
            }),
          ),
          const SizedBox(height: 18),
          if (values.length < 2)
            const EmptyCard(
              title: 'Yeterli gerçek veri yok',
              text:
                  'API gerçek fiyat noktaları biriktirdikçe seçilen aralık burada oluşacak.',
              icon: Icons.show_chart,
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  height: 280,
                  child: LayoutBuilder(
                    builder: (context, box) => GestureDetector(
                      onHorizontalDragUpdate: (d) => setState(
                        () => selected =
                            ((d.localPosition.dx / box.maxWidth) *
                                    (values.length - 1))
                                .round()
                                .clamp(0, values.length - 1),
                      ),
                      onTapDown: (d) => setState(
                        () => selected =
                            ((d.localPosition.dx / box.maxWidth) *
                                    (values.length - 1))
                                .round()
                                .clamp(0, values.length - 1),
                      ),
                      child: Sparkline(values, pulse: true),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          const Text(
            'Grafiğe dokunup sürükleyerek fiyatı inceleyin.',
            style: TextStyle(color: AppColors.muted),
          ),
          const LegalNote(),
        ],
      ),
    );
  }
}

class AlarmScreen extends ConsumerStatefulWidget {
  const AlarmScreen({super.key});
  @override
  ConsumerState<AlarmScreen> createState() => _AlarmState();
}

class _AlarmState extends ConsumerState<AlarmScreen> {
  final value = TextEditingController();
  String key = 'gram';
  bool above = true;
  String? error;

  @override
  void dispose() {
    value.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final target = parseTr(value.text);
    if (target <= 0) {
      setState(() => error = 'Geçerli bir fiyat yaz.');
      return;
    }
    final allowed = await requestNotificationPermission();
    await ref.read(alarmsProvider.notifier).add(key, above, target);
    value.clear();
    if (!mounted) return;
    setState(() => error = null);
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          allowed
              ? 'Alarm kuruldu. Fiyat gelince bildirim gönderilir.'
              : 'Alarm kuruldu ama bildirim izni kapalı; telefon ayarlarından açabilirsin.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alarms = ref.watch(alarmsProvider);
    final p = ref.watch(priceProvider).valueOrNull;
    final now = p?.sellFor(key) ?? 0;
    return PageFrame(
      title: 'Fiyat Alarmı',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            defaultTargetPlatform == TargetPlatform.iOS
                ? 'Seçtiğin altın belirlediğin fiyata gelince bildirim gönderilir. Uygulama kapalıyken de iOS\'un izin verdiği aralıklarla kontrol edilir.'
                : 'Seçtiğin altın belirlediğin fiyata gelince bildirim gönderilir. Uygulama kapalıyken de yaklaşık 15 dakikada bir kontrol edilir.',
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: key,
            decoration: const InputDecoration(labelText: 'Ne izlensin?'),
            items: [
              for (final e in alarmItems.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => key = v!),
          ),
          if (now > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                'Şu an satış: ${trMoney.format(now)}',
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Üstüne çıkınca')),
              ButtonSegment(value: false, label: Text('Altına inince')),
            ],
            selected: {above},
            showSelectedIcon: false,
            onSelectionChanged: (v) => setState(() => above = v.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: value,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Hedef fiyat',
              suffixText: 'TL',
              errorText: error,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _add, child: const Text('Alarm Kur')),
          const SectionTitle('Alarmlarım'),
          if (alarms.isEmpty)
            const EmptyCard(
              title: 'Alarm yok',
              text: 'Takip etmek istediğin fiyatı yukarıdan ekle.',
              icon: Icons.notifications_outlined,
            )
          else
            for (final a in alarms.reversed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    title: Text(a.label),
                    subtitle: Text(
                      '${trMoney.format(a.target)} ${a.above ? 'üstüne çıkınca' : 'altına inince'}'
                      '${a.firedAt != null && !a.active ? ' · çaldı' : ''}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: a.active,
                          onChanged: (v) =>
                              ref.read(alarmsProvider.notifier).toggle(a.id, v),
                        ),
                        IconButton(
                          tooltip: 'Sil',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () =>
                              ref.read(alarmsProvider.notifier).remove(a.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          const LegalNote(),
        ],
      ),
    );
  }
}

class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});
  @override
  State<ZakatScreen> createState() => _ZakatState();
}

class _ZakatState extends State<ZakatScreen> {
  final grams = TextEditingController(text: '80,18');
  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, _) {
      final p = ref.watch(priceProvider).valueOrNull;
      final amount = parseTr(grams.text);
      final due = p == null ? 0.0 : zakatAmount(amount, p.gramFine);
      return PageFrame(
        title: 'Zekât hesabı',
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            BigInput(
              controller: grams,
              suffix: 'has gram',
              onTap: () async {
                final v = await showNumberPad(context, grams.text);
                if (v != null) {
                  setState(() => grams.text = v);
                }
              },
            ),
            const SizedBox(height: 24),
            HeroCard(
              label: amount < 80.18
                  ? 'Nisap eşiğinin altında'
                  : '%2,5 zekât tutarı',
              value: amount < 80.18
                  ? 'Zekât hesaplanmadı'
                  : trMoney.format(due),
              detail: 'Nisap eşiği: 80,18 has gram',
            ),
            const SizedBox(height: 16),
            const Text(
              'Bu araç yalnızca matematiksel hesap yapar. Dinî değerlendirmeniz için yetkili bir uzmana danışabilirsiniz.',
              style: TextStyle(color: AppColors.muted),
            ),
            const LegalNote(),
          ],
        ),
      );
    },
  );
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<SettingsScreen> {
  Future<bool> _confirmPin(BuildContext context) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (c) => _ConfirmPinSheet(ref: ref),
    );
    return ok == true;
  }

  late Map<String, double> values = {...ref.read(localStoreProvider).markups};
  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Ayarlar',
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Makas ve işçilik',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        const Text(
          'Kuyumcunuzun oranlarına göre düzenleyin.',
          style: TextStyle(color: AppColors.muted),
        ),
        for (final s in goldSpecs.take(8))
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.name),
            trailing: SizedBox(
              width: 105,
              child: TextFormField(
                initialValue:
                    (values[s.key] ??
                            (s.key == 'bilezik22'
                                ? 8
                                : s.byWeight
                                ? 2
                                : 3))
                        .toStringAsFixed(1),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(suffixText: '%'),
                onChanged: (v) {
                  values[s.key] = parseTr(v);
                  ref.read(localStoreProvider).saveMarkups(values);
                },
              ),
            ),
          ),
        const SectionTitle('Güvenlik'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.lock_outline),
                title: const Text('PIN İle Kilitle'),
                subtitle: const Text(
                  'Uygulama her açıldığında 4 haneli PIN sorulur.',
                ),
                value: ref.watch(pinLockProvider.notifier).enabled,
                onChanged: (on) async {
                  final n = ref.read(pinLockProvider.notifier);
                  if (on) {
                    await showSetPin(context, ref);
                  } else {
                    final ok = await _confirmPin(context);
                    if (ok) await n.clearPin();
                  }
                  setState(() {});
                },
              ),
              if (ref.watch(pinLockProvider.notifier).enabled) ...[
                const Divider(height: 1),
                FutureBuilder<bool>(
                  future: biometricAvailable(),
                  builder: (context, snap) => snap.data == true
                      ? SwitchListTile(
                          secondary: const Icon(Icons.fingerprint),
                          title: const Text('Parmak İzi / Yüz İle Aç'),
                          subtitle: const Text(
                            'PIN yerine telefonunun biyometrik kilidini kullan.',
                          ),
                          value: ref.read(pinLockProvider.notifier).biometric,
                          onChanged: (on) async {
                            await ref
                                .read(pinLockProvider.notifier)
                                .setBiometric(on);
                            setState(() {});
                          },
                        )
                      : const SizedBox.shrink(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.password_outlined),
                  title: const Text('PIN Kodunu Değiştir'),
                  onTap: () async {
                    if (await _confirmPin(context) && context.mounted) {
                      await showSetPin(context, ref);
                    }
                  },
                ),
              ],
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.visibility_off_outlined),
                title: const Text('Tutarları Gizle'),
                subtitle: const Text(
                  'Cüzdan, altınlarım ve bütçe tutarları bulanık görünür. Göz simgesiyle anında açıp kapatabilirsin.',
                ),
                value: ref.watch(hideAmountsProvider),
                onChanged: (v) => ref.read(hideAmountsProvider.notifier).set(v),
              ),
            ],
          ),
        ),
        const SectionTitle('Görünüm'),
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.light_mode_outlined),
          title: Text('Açık tema'),
          subtitle: Text('Hasgram yalnızca açık temayı kullanır.'),
        ),
        const SectionTitle('Hakkında'),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Hasgram 0.1.0\n\nFiyatlar kendi API’miz üzerinden sağlanır. Verileriniz yalnızca bu cihazda tutulur. Bu uygulama alım veya satım önerisi sunmaz.',
            ),
          ),
        ),
        const LegalNote(),
      ],
    ),
  );
}

class _ConfirmPinSheet extends StatefulWidget {
  const _ConfirmPinSheet({required this.ref});
  final WidgetRef ref;
  @override
  State<_ConfirmPinSheet> createState() => _ConfirmPinSheetState();
}

class _ConfirmPinSheetState extends State<_ConfirmPinSheet> {
  String? error;
  int seed = 0;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
      child: PinPad(
        key: ValueKey(seed),
        title: 'Mevcut PIN Kodu',
        subtitle: 'Devam etmek için mevcut kodunu gir.',
        error: error,
        onDone: (pin, clear) {
          if (widget.ref.read(pinLockProvider.notifier).check(pin)) {
            Navigator.pop(context, true);
          } else {
            setState(() {
              error = 'PIN hatalı.';
              seed++;
            });
          }
        },
      ),
    ),
  );
}
