import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../data/app_store.dart';
import 'theme.dart';

const _hideKey = 'privacy_hide_amounts';
const _pinKey = 'privacy_pin_hash';
const _saltKey = 'privacy_pin_salt';
const _bioKey = 'privacy_biometric';

final _auth = LocalAuthentication();

/// Cihazda parmak izi / yüz tanıma kullanılabilir mi?
Future<bool> biometricAvailable() async {
  try {
    return await _auth.isDeviceSupported() &&
        (await _auth.getAvailableBiometrics()).isNotEmpty;
  } catch (_) {
    return false;
  }
}

/// Kişisel tutarları (cüzdan, altınlarım, bütçe) gizleme anahtarı.
class HideAmounts extends StateNotifier<bool> {
  HideAmounts(this.ref)
    : super(ref.read(sharedPreferencesProvider).getBool(_hideKey) ?? false);
  final Ref ref;
  void toggle() => set(!state);
  void set(bool v) {
    state = v;
    ref.read(sharedPreferencesProvider).setBool(_hideKey, v);
  }
}

final hideAmountsProvider = StateNotifierProvider<HideAmounts, bool>(
  (ref) => HideAmounts(ref),
);

/// PIN kilidi. PIN düz metin saklanmaz: rastgele tuz + SHA-256 özeti tutulur.
class PinLock extends StateNotifier<bool> {
  PinLock(this.ref) : super(false) {
    state = enabled; // PIN varsa uygulama kilitli açılır.
  }
  final Ref ref;
  int _fails = 0;
  DateTime? _blockedUntil;

  bool get enabled =>
      ref.read(sharedPreferencesProvider).getString(_pinKey) != null;

  String _hash(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  Future<void> setPin(String pin) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final r = Random.secure();
    final salt = base64Url.encode(List.generate(16, (_) => r.nextInt(256)));
    await prefs.setString(_saltKey, salt);
    await prefs.setString(_pinKey, _hash(pin, salt));
  }

  bool get biometric =>
      enabled &&
      (ref.read(sharedPreferencesProvider).getBool(_bioKey) ?? false);

  Future<void> setBiometric(bool on) =>
      ref.read(sharedPreferencesProvider).setBool(_bioKey, on);

  /// Parmak izi / yüz ile açmayı dener.
  Future<bool> unlockWithBiometric() async {
    if (!biometric) return false;
    try {
      final ok = await _auth.authenticate(
        localizedReason: 'Hasgram\'ı açmak için doğrula',
        biometricOnly: true,
      );
      if (ok) {
        _fails = 0;
        state = false;
      }
      return ok;
    } catch (_) {
      return false;
    }
  }

  Future<void> clearPin() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_bioKey);
    await prefs.remove(_pinKey);
    await prefs.remove(_saltKey);
    state = false;
  }

  /// Saniye cinsinden kalan bekleme; 0 ise deneme yapılabilir.
  int get waitSeconds {
    final until = _blockedUntil;
    if (until == null) return 0;
    final s = until.difference(DateTime.now()).inSeconds;
    return s > 0 ? s + 1 : 0;
  }

  bool check(String pin) {
    final prefs = ref.read(sharedPreferencesProvider);
    final hash = prefs.getString(_pinKey), salt = prefs.getString(_saltKey);
    if (hash == null || salt == null) return true;
    return _hash(pin, salt) == hash;
  }

  bool unlock(String pin) {
    if (waitSeconds > 0) return false;
    if (check(pin)) {
      _fails = 0;
      state = false;
      return true;
    }
    _fails++;
    if (_fails >= 5) {
      _blockedUntil = DateTime.now().add(Duration(seconds: 30 * (_fails - 4)));
    }
    return false;
  }

  void lock() {
    if (enabled) state = true;
  }

  /// PIN unutulursa: tüm yerel kişisel veriler silinir, kilit kalkar.
  Future<void> wipe() async {
    final prefs = ref.read(sharedPreferencesProvider);
    for (final k in ['holdings', 'gifts', 'budget_v1', 'goal', 'alarms']) {
      await prefs.remove(k);
    }
    await clearPin();
  }
}

final pinLockProvider = StateNotifierProvider<PinLock, bool>(
  (ref) => PinLock(ref),
);

/// Gizleme açıkken içeriği bulanıklaştırır.
class Private extends ConsumerWidget {
  const Private({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(hideAmountsProvider)) return child;
    return ClipRect(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 11, sigmaY: 11),
        child: ExcludeSemantics(child: IgnorePointer(child: child)),
      ),
    );
  }
}

/// Göz simgesi: tutarları gizle / göster.
class HideToggle extends ConsumerWidget {
  const HideToggle({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(hideAmountsProvider);
    return IconButton(
      tooltip: hidden ? 'Tutarları göster' : 'Tutarları gizle',
      onPressed: () => ref.read(hideAmountsProvider.notifier).toggle(),
      icon: Icon(
        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AppColors.ink,
      ),
    );
  }
}

/// 4 haneli PIN girişi (tuş takımı).
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onDone,
    this.subtitle,
    this.error,
  });
  final String title;
  final String? subtitle, error;
  final void Function(String pin, VoidCallback clear) onDone;
  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String pin = '';
  void _tap(String k) {
    setState(() {
      if (k == 'del') {
        if (pin.isNotEmpty) pin = pin.substring(0, pin.length - 1);
      } else if (pin.length < 4) {
        pin += k;
      }
    });
    if (pin.length == 4) {
      final p = pin;
      Future<void>.delayed(const Duration(milliseconds: 120), () {
        if (mounted) widget.onDone(p, () => setState(() => pin = ''));
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        widget.title,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      if (widget.subtitle != null) ...[
        const SizedBox(height: 6),
        Text(
          widget.subtitle!,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted),
        ),
      ],
      const SizedBox(height: 22),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 4; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              margin: const EdgeInsets.symmetric(horizontal: 8),
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < pin.length ? AppColors.ink : AppColors.line,
              ),
            ),
        ],
      ),
      SizedBox(
        height: 30,
        child: Center(
          child: widget.error == null
              ? null
              : Text(
                  widget.error!,
                  style: const TextStyle(color: AppColors.down, fontSize: 13),
                ),
        ),
      ),
      for (final row in const [
        ['1', '2', '3'],
        ['4', '5', '6'],
        ['7', '8', '9'],
        ['', '0', 'del'],
      ])
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final k in row)
              Padding(
                padding: const EdgeInsets.all(7),
                child: SizedBox(
                  width: 74,
                  height: 62,
                  child: k.isEmpty
                      ? null
                      : Material(
                          color: k == 'del' ? Colors.white : AppColors.soft,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _tap(k),
                            child: Center(
                              child: k == 'del'
                                  ? const Icon(Icons.backspace_outlined)
                                  : Text(
                                      k,
                                      style: const TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                ),
              ),
          ],
        ),
    ],
  );
}

/// Kilit ekranı: uygulamanın tamamını örter.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});
  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String? error;
  int seed = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(pinLockProvider.notifier).unlockWithBiometric();
    });
  }

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: AppColors.markYellow,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_outline, size: 28),
              ),
              const SizedBox(height: 16),
              PinPad(
                key: ValueKey(seed),
                title: 'Hasgram Kilitli',
                subtitle: 'Devam etmek için PIN kodunu gir.',
                error: error,
                onDone: (pin, clear) {
                  final n = ref.read(pinLockProvider.notifier);
                  if (n.unlock(pin)) return;
                  final w = n.waitSeconds;
                  setState(() {
                    error = w > 0
                        ? 'Çok fazla hatalı deneme. $w sn bekle.'
                        : 'PIN hatalı, tekrar dene.';
                    seed++;
                  });
                },
              ),
              if (ref.read(pinLockProvider.notifier).biometric)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: OutlinedButton.icon(
                    onPressed: () => ref
                        .read(pinLockProvider.notifier)
                        .unlockWithBiometric(),
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Parmak İzi / Yüz İle Aç'),
                  ),
                ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _forgot,
                child: const Text('PIN Kodunu Unuttum'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Future<void> _forgot() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('PIN Sıfırlansın mı?'),
        content: const Text(
          'Güvenlik için PIN sıfırlanınca bu cihazdaki altın kayıtların, bütçen ve takı defterin silinir. Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.down),
            child: const Text('Sil ve Sıfırla'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await ref.read(pinLockProvider.notifier).wipe();
    ref.invalidate(holdingsProvider);
    ref.invalidate(giftsProvider);
    ref.invalidate(budgetProvider);
  }
}

/// PIN belirleme akışı (iki kez girilir). Başarılıysa true döner.
Future<bool> showSetPin(BuildContext context, WidgetRef ref) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (c) => const _SetPinSheet(),
  );
  return ok == true;
}

class _SetPinSheet extends ConsumerStatefulWidget {
  const _SetPinSheet();
  @override
  ConsumerState<_SetPinSheet> createState() => _SetPinSheetState();
}

class _SetPinSheetState extends ConsumerState<_SetPinSheet> {
  String? first, error;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
      child: PinPad(
        key: ValueKey(first),
        title: first == null ? 'Yeni PIN Belirle' : 'PIN Kodunu Tekrarla',
        subtitle: '4 haneli bir kod seç.',
        error: error,
        onDone: (pin, clear) async {
          if (first == null) {
            setState(() {
              first = pin;
              error = null;
            });
          } else if (first == pin) {
            await ref.read(pinLockProvider.notifier).setPin(pin);
            if (context.mounted) Navigator.pop(context, true);
          } else {
            setState(() {
              first = null;
              error = 'Kodlar eşleşmedi, baştan gir.';
            });
          }
        },
      ),
    ),
  );
}
