import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets.dart';

class RollingMoney extends StatefulWidget {
  const RollingMoney(this.value, {super.key, this.style});
  final double value;
  final TextStyle? style;

  @override
  State<RollingMoney> createState() => _RollingMoneyState();
}

class _RollingMoneyState extends State<RollingMoney> {
  double? previous;
  Color? flashColor;

  @override
  void didUpdateWidget(covariant RollingMoney oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      previous = oldWidget.value;
      flashColor = widget.value > oldWidget.value
          ? const Color(0xFF16A34A)
          : const Color(0xFFDC2626);
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => flashColor = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: previous ?? widget.value, end: widget.value),
    duration: const Duration(milliseconds: 650),
    curve: Curves.easeOutCubic,
    builder: (context, amount, child) => AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 450),
      style: (widget.style ?? DefaultTextStyle.of(context).style).copyWith(
        fontFamily: 'Outfit',
        fontFamilyFallback: const ['LiraFallback'],
        fontFeatures: const [FontFeature.tabularFigures()],
        color:
            flashColor ??
            widget.style?.color ??
            DefaultTextStyle.of(context).style.color,
      ),
      child: _MoneyText(amount),
    ),
  );
}

class _MoneyText extends StatelessWidget {
  const _MoneyText(this.value);
  final double value;

  @override
  Widget build(BuildContext context) {
    final formatted = trMoney.format(value);
    if (value.abs() < 1000) return Text(formatted);
    final separator = formatted.lastIndexOf(',');
    if (separator < 0) return Text(formatted);
    final baseSize = DefaultTextStyle.of(context).style.fontSize ?? 14;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: formatted.substring(0, separator)),
          TextSpan(
            text: formatted.substring(separator),
            style: TextStyle(fontSize: baseSize * .58),
          ),
        ],
      ),
    );
  }
}

class ChangePill extends StatelessWidget {
  const ChangePill(this.percent, {super.key});
  final double percent;
  @override
  Widget build(BuildContext context) {
    final up = percent >= 0;
    final color = up ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            up ? Icons.arrow_upward : Icons.arrow_downward,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 3),
          Text(
            '%${trPercent.format(percent.abs())}',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class LiveStatus extends StatefulWidget {
  const LiveStatus(this.updatedAt, {super.key});
  final DateTime updatedAt;
  @override
  State<LiveStatus> createState() => _LiveStatusState();
}

class _LiveStatusState extends State<LiveStatus>
    with SingleTickerProviderStateMixin {
  late final AnimationController pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);
  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
    stream: Stream.periodic(const Duration(seconds: 1), (i) => i),
    builder: (context, snapshot) {
      final seconds = math.max(
        0,
        DateTime.now().difference(widget.updatedAt.toLocal()).inSeconds,
      );
      return Row(
        children: [
          FadeTransition(
            opacity: Tween(begin: .35, end: 1.0).animate(pulse),
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF16A34A),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              'son güncelleme $seconds sn önce',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
        ],
      );
    },
  );
}

class Sparkline extends StatefulWidget {
  const Sparkline(this.values, {super.key, this.pulse = false});
  final List<double> values;
  final bool pulse;
  @override
  State<Sparkline> createState() => _SparklineState();
}

class _SparklineState extends State<Sparkline>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.pulse) controller.repeat();
  }

  @override
  void didUpdateWidget(covariant Sparkline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulse && !controller.isAnimating) controller.repeat();
    if (!widget.pulse && controller.isAnimating) controller.stop();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.values.length < 2) {
      return const Center(
        child: Text(
          'Gerçek fiyat noktaları biriktikçe grafik oluşacak.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      );
    }
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) => CustomPaint(
        painter: SparkPainter(
          widget.values,
          showLabel: widget.pulse,
          pulsePhase: widget.pulse ? controller.value : 0,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class SparkPainter extends CustomPainter {
  SparkPainter(this.values, {this.showLabel = false, this.pulsePhase = 0});
  final List<double> values;
  final bool showLabel;
  final double pulsePhase;
  @override
  void paint(Canvas canvas, Size size) {
    final lo = values.reduce(math.min),
        hi = values.reduce(math.max),
        range = math.max(hi - lo, 1);
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = i / (values.length - 1) * size.width;
      final y =
          size.height - 14 - (values[i] - lo) / range * (size.height - 28);
      points.add(Offset(x, y));
    }
    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1], current = points[i];
      final middle = (previous.dx + current.dx) / 2;
      line.cubicTo(
        middle,
        previous.dy,
        middle,
        current.dy,
        current.dx,
        current.dy,
      );
    }
    final fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.ink.withValues(alpha: .18),
            AppColors.ink.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    final y =
        size.height - 14 - (values.last - lo) / range * (size.height - 28);
    canvas.drawCircle(Offset(size.width, y), 5, Paint()..color = AppColors.ink);
    if (showLabel) {
      canvas.drawCircle(
        Offset(size.width, y),
        7 + pulsePhase * 7,
        Paint()..color = AppColors.ink.withValues(alpha: .2 * (1 - pulsePhase)),
      );
    }
    if (showLabel) {
      final label = trMoney.format(values.last);
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontFamily: 'Outfit',
            fontFamilyFallback: ['LiraFallback'],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final left = math.max(0.0, size.width - tp.width - 18);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, math.max(0, y - 32), tp.width + 14, 24),
        const Radius.circular(12),
      );
      canvas.drawRRect(rect, Paint()..color = AppColors.ink);
      tp.paint(canvas, Offset(left + 7, math.max(0, y - 32) + 6));
    }
  }

  @override
  bool shouldRepaint(SparkPainter old) =>
      old.values != values || old.pulsePhase != pulsePhase;
}
