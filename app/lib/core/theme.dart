import 'package:flutter/material.dart';

/// Site ile aynı dil: beyaz zemin, siyah mürekkep, fosforlu kalem vurguları.
abstract final class AppColors {
  static const background = Colors.white,
      ink = Color(0xFF0B0B0C),
      muted = Color(0xFF6B6B73),
      line = Color(0xFFECECEF),
      soft = Color(0xFFF4F4F6),
      card = Colors.white;
  static const markPink = Color(0xFFFDE4E8),
      markYellow = Color(0xFFFFF3C2),
      markGreen = Color(0xFFDDF4E2),
      up = Color(0xFF16A34A),
      down = Color(0xFFDC2626);
  // Eski adlar (geriye uyum).
  static const yellow = markYellow, peach = markPink, gold = markYellow;
}

const _radius = BorderRadius.all(Radius.circular(16));

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'Outfit',
  fontFamilyFallback: const ['LiraFallback'],
  scaffoldBackgroundColor: AppColors.background,
  splashFactory: InkSparkle.splashFactory,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.ink,
    brightness: Brightness.light,
    primary: AppColors.ink,
    onPrimary: Colors.white,
    secondaryContainer: AppColors.soft,
    onSecondaryContainer: AppColors.ink,
    surface: AppColors.card,
    surfaceTint: Colors.transparent,
  ),
  dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
  textTheme: const TextTheme(
    headlineLarge: TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w700,
      height: 1.05,
      letterSpacing: -1,
      color: AppColors.ink,
    ),
    headlineMedium: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w700,
      letterSpacing: -.8,
      color: AppColors.ink,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -.3,
      color: AppColors.ink,
    ),
    bodyLarge: TextStyle(fontSize: 16, color: AppColors.ink),
    bodyMedium: TextStyle(fontSize: 14, color: AppColors.ink),
  ),
  cardTheme: const CardThemeData(
    elevation: 0,
    color: Colors.white,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: _radius,
      side: BorderSide(color: AppColors.line),
    ),
  ),
  listTileTheme: const ListTileThemeData(
    titleTextStyle: TextStyle(
      fontFamily: 'Outfit',
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    subtitleTextStyle: TextStyle(
      fontFamily: 'Outfit',
      fontSize: 12.5,
      color: AppColors.muted,
    ),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    filled: true,
    fillColor: AppColors.soft,
    border: OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: AppColors.ink, width: 1.4),
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.ink,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      textStyle: const TextStyle(
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w600,
        fontSize: 15,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.ink,
      side: const BorderSide(color: AppColors.line),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.ink,
      textStyle: const TextStyle(
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  segmentedButtonTheme: SegmentedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) =>
            s.contains(WidgetState.selected) ? AppColors.ink : AppColors.soft,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.ink,
      ),
      side: const WidgetStatePropertyAll(BorderSide(color: AppColors.soft)),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    ),
  ),
  tabBarTheme: const TabBarThemeData(
    labelColor: AppColors.ink,
    unselectedLabelColor: AppColors.muted,
    indicatorColor: AppColors.ink,
    dividerColor: AppColors.line,
    labelStyle: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w700),
    unselectedLabelStyle: TextStyle(
      fontFamily: 'Outfit',
      fontWeight: FontWeight.w500,
    ),
  ),
  chipTheme: const ChipThemeData(
    backgroundColor: AppColors.soft,
    selectedColor: AppColors.ink,
    side: BorderSide.none,
    shape: StadiumBorder(),
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: AppColors.ink,
    linearTrackColor: AppColors.soft,
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    indicatorColor: AppColors.markYellow,
    height: 68,
    iconTheme: const WidgetStatePropertyAll(
      IconThemeData(color: AppColors.ink, size: 23),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (s) => TextStyle(
        fontFamily: 'Outfit',
        fontSize: 11.5,
        fontWeight: s.contains(WidgetState.selected)
            ? FontWeight.w700
            : FontWeight.w500,
        color: AppColors.ink,
      ),
    ),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      fontFamily: 'Outfit',
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: -.4,
      color: AppColors.ink,
    ),
  ),
);

/// Sitedeki <mark> gibi fosforlu kalem vurgusu.
class Mark extends StatelessWidget {
  const Mark(
    this.text, {
    super.key,
    this.color = AppColors.markYellow,
    this.style,
  });
  final String text;
  final Color color;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      text,
      style:
          style ??
          const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
    ),
  );
}

/// Beyaz, ince çizgili kart kutusu.
BoxDecoration panel({Color color = Colors.white}) => BoxDecoration(
  color: color,
  borderRadius: _radius,
  border: Border.all(color: AppColors.line),
);
