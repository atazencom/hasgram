import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'theme.dart';

final _trMoneyNumber = NumberFormat.currency(
  locale: 'tr_TR',
  symbol: '',
  decimalDigits: 2,
);

/// Turkish lira is written after the amount in Turkish typography.
final trMoney = _TurkishMoneyFormat();
final trNumber = NumberFormat.decimalPattern('tr_TR');
final trPercent = NumberFormat('0.00', 'tr_TR');

class _TurkishMoneyFormat {
  String format(num value) => '${_trMoneyNumber.format(value).trim()} ₺';
}

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    required this.child,
    this.action,
  });
  final String title;
  final Widget child;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: action == null ? null : [action!, const SizedBox(width: 12)],
    ),
    body: SafeArea(child: child),
  );
}

class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.label,
    required this.value,
    this.detail,
  });
  final String label, value;
  final String? detail;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: panel(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Mark(label),
        const SizedBox(height: 14),
        FittedBox(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 46,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.6,
              color: AppColors.ink,
            ),
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: 8),
          Text(detail!, style: const TextStyle(color: AppColors.muted)),
        ],
      ],
    ),
  );
}

class LegalNote extends StatelessWidget {
  const LegalNote({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 18),
    child: Text(
      'Yaklaşık değerdir, kuyumcu fiyatı farklı olabilir.',
      style: TextStyle(fontSize: 12, color: AppColors.muted),
    ),
  );
}

class EmptyCard extends StatelessWidget {
  const EmptyCard({
    super.key,
    required this.title,
    required this.text,
    this.icon = Icons.inbox_outlined,
  });
  final String title, text;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.markYellow,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 26, color: AppColors.ink),
          ),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 26, bottom: 12),
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );
}

class BigInput extends StatelessWidget {
  const BigInput({
    super.key,
    required this.controller,
    required this.suffix,
    this.onTap,
  });
  final TextEditingController controller;
  final String suffix;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    readOnly: onTap != null,
    onTap: onTap,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    style: const TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w700,
      letterSpacing: -1.2,
    ),
    decoration: InputDecoration(
      suffixText: suffix,
      suffixStyle: const TextStyle(fontSize: 18, color: AppColors.muted),
    ),
  );
}

Future<String?> showNumberPad(BuildContext context, String initial) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _NumberPad(initial: initial),
    );

class _NumberPad extends StatefulWidget {
  const _NumberPad({required this.initial});
  final String initial;
  @override
  State<_NumberPad> createState() => _NumberPadState();
}

class _NumberPadState extends State<_NumberPad> {
  late String value = widget.initial;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              value.isEmpty ? '0' : value,
              style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 12),
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            [',', '0', '⌫'],
          ])
            Row(
              children: [
                for (final key in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: OutlinedButton(
                        onPressed: () => setState(() {
                          if (key == '⌫') {
                            if (value.isNotEmpty) {
                              value = value.substring(0, value.length - 1);
                            }
                          } else if (key == ',' && !value.contains(',')) {
                            value += '${value.isEmpty ? '0' : ''},';
                          } else if (key != ',') {
                            value += key;
                          }
                        }),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 58),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          side: const BorderSide(color: AppColors.line),
                        ),
                        child: key == '⌫'
                            ? const Icon(Icons.backspace_outlined)
                            : Text(
                                key,
                                style: const TextStyle(
                                  fontSize: 24,
                                  color: AppColors.ink,
                                ),
                              ),
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, value),
              child: const Text('Tamam'),
            ),
          ),
        ],
      ),
    ),
  );
}

double parseTr(String value) =>
    double.tryParse(value.replaceAll('.', '').replaceAll(',', '.')) ?? 0;
