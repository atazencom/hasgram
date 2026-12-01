import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../data/app_store.dart';

const introSeenKey = 'intro_seen_v1';

class IntroSeen extends StateNotifier<bool> {
  IntroSeen(this.ref)
    : super(ref.read(sharedPreferencesProvider).getBool(introSeenKey) ?? false);
  final Ref ref;
  void done() {
    state = true;
    ref.read(sharedPreferencesProvider).setBool(introSeenKey, true);
  }
}

final introSeenProvider = StateNotifierProvider<IntroSeen, bool>(
  (ref) => IntroSeen(ref),
);

class _Page {
  const _Page(this.mark, this.markColor, this.title, this.text, this.art);
  final String mark, title, text;
  final Color markColor;
  final Widget art;
}

/// İlk açılışta bir kez gösterilen tanıtım.
class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});
  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  final controller = PageController();
  int page = 0;

  static const pages = [
    _Page(
      'Canlı Fiyat',
      AppColors.markYellow,
      'Altın Fiyatı Cebinde',
      'Gram, çeyrek, ata, bilezik ve gümüşün alış-satış fiyatlarını anlık takip et.',
      _PriceArt(),
    ),
    _Page(
      'Hesapla',
      AppColors.markPink,
      'Paran Kaç Çeyrek Eder?',
      'Elindeki parayla kaç çeyrek ya da kaç gram alabileceğini saniyesinde gör.',
      _CalcArt(),
    ),
    _Page(
      'Cüzdanım',
      AppColors.markGreen,
      'Altının ve Bütçen Tek Yerde',
      'Altınlarını ekle, maaşını ve giderlerini yaz; toplam varlığını ve ayda ne kaldığını gör.',
      _WalletArt(),
    ),
    _Page(
      'Gizlilik',
      AppColors.markYellow,
      'Bilgilerin Sadece Sende',
      'Kayıtların yalnızca bu telefonda durur. İstersen PIN ile kilitle, tutarları tek dokunuşla gizle.',
      _LockArt(),
    ),
  ];

  bool get last => page == pages.length - 1;

  void _next() {
    if (last) {
      ref.read(introSeenProvider.notifier).done();
    } else {
      controller.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 8, 0),
            child: Row(
              children: [
                Image.asset(
                  'assets/brand/wordmark.png',
                  height: 22,
                  semanticLabel: 'Hasgram',
                ),
                const Spacer(),
                AnimatedOpacity(
                  opacity: last ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                    onPressed: last
                        ? null
                        : () => ref.read(introSeenProvider.notifier).done(),
                    child: const Text('Atla'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: controller,
              itemCount: pages.length,
              onPageChanged: (i) => setState(() => page = i),
              itemBuilder: (context, i) {
                final p = pages[i];
                return LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(child: p.art),
                          const SizedBox(height: 36),
                          Mark(p.mark, color: p.markColor),
                          const SizedBox(height: 12),
                          Text(
                            p.title,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            p.text,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.45,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
            child: Row(
              children: [
                for (var i = 0; i < pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.only(right: 6),
                    width: i == page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == page ? AppColors.ink : AppColors.line,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: _next,
                  child: Text(last ? 'Hadi Başlayalım' : 'Devam'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

// --- Sayfa görselleri (örnek gösterim) ---

class _Frame extends StatelessWidget {
  const _Frame({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: 300,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.line),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0D000000),
          blurRadius: 30,
          offset: Offset(0, 14),
        ),
      ],
    ),
    child: child,
  );
}

const _big = TextStyle(
  fontSize: 34,
  fontWeight: FontWeight.w700,
  letterSpacing: -1.2,
  color: AppColors.ink,
);
const _small = TextStyle(fontSize: 13, color: AppColors.muted);

class _PriceArt extends StatelessWidget {
  const _PriceArt();
  @override
  Widget build(BuildContext context) => _Frame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Gram Altın', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        const Text('5.775 ₺', style: _big),
        const SizedBox(height: 8),
        const Mark('+%0,14 bugün', color: AppColors.markGreen),
        const SizedBox(height: 16),
        SizedBox(
          height: 70,
          child: CustomPaint(
            size: const Size(260, 70),
            painter: _WavePainter(),
          ),
        ),
      ],
    ),
  );
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pts = [.7, .62, .66, .5, .55, .42, .46, .3, .34, .18, .1];
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final x = size.width * i / (pts.length - 1), y = size.height * pts[i];
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.up
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CalcArt extends StatelessWidget {
  const _CalcArt();
  @override
  Widget build(BuildContext context) => _Frame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Param', style: _small),
        const Text('100.000 ₺', style: _big),
        const SizedBox(height: 14),
        const Divider(),
        const SizedBox(height: 10),
        for (final r in const [
          ('Çeyrek Altın', '10 adet'),
          ('Yarım Altın', '5 adet'),
          ('Gram Altın', '17,3 gram'),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Text(r.$1, style: const TextStyle(fontSize: 15)),
                const Spacer(),
                Text(
                  r.$2,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _WalletArt extends StatelessWidget {
  const _WalletArt();
  @override
  Widget build(BuildContext context) => _Frame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Mark('Cüzdanım'),
        const SizedBox(height: 10),
        const Text('Toplam Varlık', style: _small),
        const Text('99.700 ₺', style: _big),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final p in const [
              ('Altın', '84.700 ₺', AppColors.markYellow),
              ('Nakit', '15.000 ₺', AppColors.markGreen),
            ]) ...[
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.soft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Mark(p.$1, color: p.$3),
                      const SizedBox(height: 6),
                      Text(
                        p.$2,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (p.$1 == 'Altın') const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    ),
  );
}

class _LockArt extends StatelessWidget {
  const _LockArt();
  @override
  Widget build(BuildContext context) => _Frame(
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.markYellow,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.lock_outline, size: 34),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 7),
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < 2 ? AppColors.ink : AppColors.line,
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.soft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.visibility_off_outlined, size: 20),
              SizedBox(width: 10),
              Text('Tutarlar gizli', style: TextStyle(fontSize: 14)),
              Spacer(),
              Text('••••• ₺', style: TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    ),
  );
}
