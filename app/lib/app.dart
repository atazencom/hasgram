import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme.dart';
import 'core/privacy.dart';
import 'core/alarms.dart';
import 'features/calculator.dart';
import 'features/home.dart';
import 'features/portfolio.dart';
import 'features/tools.dart';
import 'features/market.dart';
import 'features/budget.dart';
import 'features/intro.dart';
import 'data/app_store.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (c, s, shell) => _Shell(shell),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/', builder: (c, s) => const HomeScreen())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/hesapla',
              builder: (c, s) => const CalculatorScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/altinlarim',
              builder: (c, s) => const PortfolioScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/butce', builder: (c, s) => const BudgetScreen()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/hedef',
      pageBuilder: (c, s) => const NoTransitionPage(child: GoalScreen()),
    ),
    GoRoute(
      path: '/dugun',
      pageBuilder: (c, s) => const NoTransitionPage(child: WeddingScreen()),
    ),
    GoRoute(
      path: '/grafik',
      pageBuilder: (c, s) => const NoTransitionPage(child: ChartScreen()),
    ),
    GoRoute(
      path: '/alarm',
      pageBuilder: (c, s) => const NoTransitionPage(child: AlarmScreen()),
    ),
    GoRoute(
      path: '/zekat',
      pageBuilder: (c, s) => const NoTransitionPage(child: ZakatScreen()),
    ),
    GoRoute(
      path: '/ayarlar',
      pageBuilder: (c, s) => const NoTransitionPage(child: SettingsScreen()),
    ),
    GoRoute(
      path: '/piyasa',
      pageBuilder: (c, s) => const NoTransitionPage(child: MarketScreen()),
    ),
  ],
);

class HasgramApp extends ConsumerStatefulWidget {
  const HasgramApp({super.key});
  @override
  ConsumerState<HasgramApp> createState() => _HasgramAppState();
}

class _HasgramAppState extends ConsumerState<HasgramApp>
    with WidgetsBindingObserver {
  Timer? _timer;

  void _startPolling() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      ref.invalidate(priceProvider);
      ref.invalidate(intradayProvider);
      ref.invalidate(seriesProvider('1g'));
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startPolling();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      ref.read(pinLockProvider.notifier).lock();
    }
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(priceProvider);
      ref.invalidate(intradayProvider);
      ref.invalidate(seriesProvider('1g'));
      _startPolling();
    } else {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(priceProvider, (prev, next) {
      final p = next.valueOrNull;
      if (p == null) return;
      checkAlarmsNow(
        ref.read(sharedPreferencesProvider),
        p,
      ).then((_) => ref.read(alarmsProvider.notifier).reload());
    });
    return MaterialApp.router(
      title: 'Hasgram',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: router,
      builder: (context, child) => Consumer(
        builder: (context, ref, _) => Stack(
          children: [
            child ?? const SizedBox(),
            if (!ref.watch(introSeenProvider))
              const Positioned.fill(child: IntroScreen()),
            const _Splash(),
            if (ref.watch(pinLockProvider))
              const Positioned.fill(child: LockScreen()),
          ],
        ),
      ),
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell(this.shell);
  final StatefulNavigationShell shell;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Ana Sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'Hesapla',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Altınlarım',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Bütçe',
          ),
        ],
      ),
    ),
  );
}

/// Kısa açılış: logo belirir, sonra ekran açılır.
class _Splash extends StatefulWidget {
  const _Splash();
  @override
  State<_Splash> createState() => _SplashState();
}

class _SplashState extends State<_Splash> with SingleTickerProviderStateMixin {
  bool done = false;
  late final AnimationController c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void initState() {
    super.initState();
    c.forward().whenComplete(() {
      if (mounted) setState(() => done = true);
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (done) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final t = c.value;
        final logoIn = Curves.easeOutCubic.transform((t / .45).clamp(0, 1));
        final out = Curves.easeIn.transform(((t - .75) / .25).clamp(0, 1));
        return IgnorePointer(
          ignoring: t > .75,
          child: Opacity(
            opacity: 1 - out,
            child: ColoredBox(
              color: Colors.white,
              child: Center(
                child: Opacity(
                  opacity: logoIn,
                  child: Transform.translate(
                    offset: Offset(0, 14 * (1 - logoIn)),
                    child: Image.asset(
                      'assets/brand/wordmark.png',
                      width: 200,
                      semanticLabel: 'Hasgram',
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
