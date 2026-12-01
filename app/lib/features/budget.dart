import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../core/privacy.dart';
import '../data/app_store.dart';
import '../data/models.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budget = ref.watch(budgetProvider);
    final price = ref.watch(priceProvider).valueOrNull;
    final quarter = price?.sellFor('ceyrek') ?? 0;
    final gram = price?.sellFor('gram') ?? 0;
    return PageFrame(
      title: 'Bütçe',
      action: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HideToggle(),
          IconButton(
            tooltip: 'Örnek verilere dön',
            icon: const Icon(Icons.restart_alt),
            onPressed: () => _confirmReset(context, ref),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Private(
            child: _ResultCard(budget: budget, quarter: quarter, gram: gram),
          ),
          const SizedBox(height: 16),
          Private(
            child: _GroupCard(
              title: 'Gelirler',
              icon: Icons.add_circle_outline,
              entries: budget.incomes,
              total: budget.income,
              addLabel: 'Gelir ekle',
              onChanged: (v) => _save(ref, budget, incomes: v),
            ),
          ),
          const SizedBox(height: 12),
          Private(
            child: _GroupCard(
              title: 'Giderler',
              icon: Icons.remove_circle_outline,
              entries: budget.expenses,
              total: budget.expense,
              addLabel: 'Gider ekle',
              onChanged: (v) => _save(ref, budget, expenses: v),
            ),
          ),
          const SizedBox(height: 12),
          Private(
            child: _GroupCard(
              title: 'Eve Alınacaklar',
              icon: Icons.chair_outlined,
              entries: budget.wishlist,
              total: budget.wishlistLeft,
              addLabel: 'Eşya ekle',
              checkable: true,
              onChanged: (v) => _save(ref, budget, wishlist: v),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _confirmReset(context, ref),
            icon: const Icon(Icons.restart_alt),
            label: const Text('Örnek verilere dön'),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 14),
            child: Text(
              'Verileriniz yalnızca bu cihazda saklanır. Altın karşılıkları piyasa satış fiyatıyla hesaplanır.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  void _save(
    WidgetRef ref,
    BudgetData old, {
    List<BudgetEntry>? incomes,
    List<BudgetEntry>? expenses,
    List<BudgetEntry>? wishlist,
  }) => ref
      .read(budgetProvider.notifier)
      .save(
        BudgetData(
          incomes: incomes ?? old.incomes,
          expenses: expenses ?? old.expenses,
          wishlist: wishlist ?? old.wishlist,
        ),
      );

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Örnek verilere dön'),
        content: const Text(
          'Mevcut bütçe listeniz örnek verilerle değiştirilecek.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
    if (yes == true) ref.read(budgetProvider.notifier).reset();
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.budget,
    required this.quarter,
    required this.gram,
  });
  final BudgetData budget;
  final double quarter, gram;

  @override
  Widget build(BuildContext context) {
    final left = budget.monthlyLeft;
    final ratio = budget.expenseRatio;
    final months = budget.monthsToFinish;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Mark('Ayda Kalan', color: AppColors.markGreen),
          const SizedBox(height: 6),
          FittedBox(
            child: Text(
              _money(left),
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w700,
                letterSpacing: -1.5,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Pill(
                Icons.circle_outlined,
                quarter > 0 && left > 0
                    ? '${(left / quarter).floor()} çeyrek'
                    : '— çeyrek',
              ),
              _Pill(
                Icons.scale_outlined,
                gram > 0 && left > 0
                    ? '${trPercent.format(left / gram)} gram'
                    : '— gram',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Gelirin gidere giden kısmı'),
              Text(
                budget.income > 0 ? '%${(ratio * 100).round()}' : '—',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 7),
          LinearProgressIndicator(
            value: ratio.clamp(0, 1),
            minHeight: 9,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: AppColors.soft,
            color: ratio > .9 ? AppColors.down : AppColors.ink,
          ),
          const SizedBox(height: 16),
          _result('Alınacakların kalan tutarı', _money(budget.wishlistLeft)),
          _result(
            'Listeyi tamamlama süresi',
            budget.wishlistLeft <= 0
                ? 'Tamamlandı'
                : left <= 0
                ? 'Gelir yetersiz'
                : _months(months),
          ),
          _result(
            'Liste kaç çeyrek eder',
            quarter > 0
                ? '${trPercent.format(budget.wishlistLeft / quarter)} çeyrek'
                : '—',
          ),
        ],
      ),
    );
  }

  Widget _result(String name, String value) => Padding(
    padding: const EdgeInsets.only(top: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(name, style: const TextStyle(color: AppColors.muted)),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.markYellow,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.title,
    required this.icon,
    required this.entries,
    required this.total,
    required this.addLabel,
    required this.onChanged,
    this.checkable = false,
  });
  final String title, addLabel;
  final IconData icon;
  final List<BudgetEntry> entries;
  final double total;
  final bool checkable;
  final ValueChanged<List<BudgetEntry>> onChanged;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Text(
                _money(total),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          if (checkable)
            const Padding(
              padding: EdgeInsets.only(top: 5),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Aldıklarınızı işaretleyin; kalan toplamdan düşsün.',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
            ),
          const SizedBox(height: 10),
          for (var i = 0; i < entries.length; i++)
            _EntryTile(
              entry: entries[i],
              checkable: checkable,
              onCheck: (v) => _replace(i, entries[i].copyWith(done: v)),
              onEdit: () async {
                final value = await _editEntry(context, entries[i]);
                if (value != null) _replace(i, value);
              },
              onDelete: () => onChanged([...entries]..removeAt(i)),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () async {
                final value = await _editEntry(
                  context,
                  const BudgetEntry(name: '', amount: 0),
                );
                if (value != null) onChanged([...entries, value]);
              },
              icon: const Icon(Icons.add),
              label: Text(addLabel),
            ),
          ),
        ],
      ),
    ),
  );

  void _replace(int i, BudgetEntry value) =>
      onChanged([...entries]..[i] = value);
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.checkable,
    required this.onCheck,
    required this.onEdit,
    required this.onDelete,
  });
  final BudgetEntry entry;
  final bool checkable;
  final ValueChanged<bool> onCheck;
  final VoidCallback onEdit, onDelete;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (checkable)
        Checkbox(value: entry.done, onChanged: (v) => onCheck(v ?? false)),
      Expanded(
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    entry.name,
                    style: TextStyle(
                      decoration: entry.done
                          ? TextDecoration.lineThrough
                          : null,
                      color: entry.done ? AppColors.muted : null,
                    ),
                  ),
                ),
                Text(
                  _money(entry.amount),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: entry.done ? AppColors.muted : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      IconButton(
        tooltip: 'Düzenle',
        visualDensity: VisualDensity.compact,
        onPressed: onEdit,
        icon: const Icon(Icons.edit_outlined, size: 20),
      ),
      IconButton(
        tooltip: 'Sil',
        visualDensity: VisualDensity.compact,
        onPressed: onDelete,
        icon: const Icon(Icons.delete_outline, size: 20),
      ),
    ],
  );
}

Future<BudgetEntry?> _editEntry(BuildContext context, BudgetEntry entry) async {
  final name = TextEditingController(text: entry.name);
  final amount = TextEditingController(
    text: entry.amount > 0 ? trNumber.format(entry.amount) : '',
  );
  return showModalBottomSheet<BudgetEntry>(
    context: context,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        24,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            entry.name.isEmpty ? 'Yeni satır' : 'Satırı düzenle',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: name,
            autofocus: entry.name.isEmpty,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Ad'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Tutar',
              suffixText: '₺',
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                final value = parseTr(amount.text);
                if (name.text.trim().isNotEmpty && value >= 0) {
                  Navigator.pop(
                    context,
                    entry.copyWith(name: name.text.trim(), amount: value),
                  );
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

String _money(double value) => '${trNumber.format(value.round())} ₺';
String _months(int value) => value >= 12
    ? '${value ~/ 12} yıl${value % 12 > 0 ? ' ${value % 12} ay' : ''}'
    : '$value ay';
