import 'dart:math' as math;

import 'package:flutter/material.dart';

const _kaabaBlack = Color(0xFF171412);
const _kaabaGold = Color(0xFFD5A64A);

class QiblaCompassDial extends StatelessWidget {
  const QiblaCompassDial({
    super.key,
    required this.turns,
    required this.semanticValue,
  });

  final double turns;
  final String semanticValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return Semantics(
      label: 'بوصلة القبلة',
      value: semanticValue,
      child: SizedBox.square(
        dimension: 292,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _DialPainter(
                  faceColor: colorScheme.surface,
                  ringColor: colorScheme.primary.withValues(alpha: 0.22),
                  tickColor: colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.55,
                  ),
                  majorTickColor: colorScheme.primary,
                  accentColor: colorScheme.primary.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              top: 2,
              child: Icon(
                Icons.arrow_drop_down_rounded,
                size: 30,
                color: colorScheme.primary,
              ),
            ),
            Positioned.fill(
              child: AnimatedRotation(
                key: const Key('qibla_needle'),
                turns: turns,
                duration: duration,
                curve: Curves.easeOutCubic,
                child: CustomPaint(
                  painter: _NeedlePainter(
                    upperColor: colorScheme.primary,
                    lowerColor: colorScheme.outlineVariant,
                    tipColor: _kaabaGold,
                  ),
                ),
              ),
            ),
            const _KaabaMarker(),
          ],
        ),
      ),
    );
  }
}

class _KaabaMarker extends StatelessWidget {
  const _KaabaMarker();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: _kaabaBlack,
          borderRadius: BorderRadius.circular(4),
        ),
        alignment: Alignment.topCenter,
        child: Container(
          margin: const EdgeInsets.only(top: 4),
          width: 24,
          height: 3.5,
          color: _kaabaGold,
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.faceColor,
    required this.ringColor,
    required this.tickColor,
    required this.majorTickColor,
    required this.accentColor,
  });

  final Color faceColor;
  final Color ringColor;
  final Color tickColor;
  final Color majorTickColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final face = Paint()..color = faceColor;
    canvas.drawCircle(center, radius - 3, face);

    final accent = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 44, accent);

    final ring = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius - 3, ring);
    canvas.drawCircle(center, radius - 46, ring);

    for (var index = 0; index < 72; index++) {
      final isMajor = index % 9 == 0;
      final isMedium = index % 3 == 0;
      final angle = index * 5 * math.pi / 180;
      final outer = radius - 12;
      final length = isMajor ? 14.0 : (isMedium ? 9.0 : 5.0);
      final start = Offset(
        center.dx + math.sin(angle) * outer,
        center.dy - math.cos(angle) * outer,
      );
      final end = Offset(
        center.dx + math.sin(angle) * (outer - length),
        center.dy - math.cos(angle) * (outer - length),
      );
      final paint = Paint()
        ..color = isMajor ? majorTickColor : tickColor
        ..strokeWidth = isMajor ? 2.4 : 1.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DialPainter oldDelegate) {
    return oldDelegate.faceColor != faceColor ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.tickColor != tickColor ||
        oldDelegate.majorTickColor != majorTickColor ||
        oldDelegate.accentColor != accentColor;
  }
}

class _NeedlePainter extends CustomPainter {
  const _NeedlePainter({
    required this.upperColor,
    required this.lowerColor,
    required this.tipColor,
  });

  final Color upperColor;
  final Color lowerColor;
  final Color tipColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final tip = Offset(center.dx, center.dy - radius + 30);
    final tail = Offset(center.dx, center.dy + radius - 84);
    final left = Offset(center.dx - 13, center.dy);
    final right = Offset(center.dx + 13, center.dy);

    final upper = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(center.dx, center.dy + 8)
      ..lineTo(left.dx, left.dy)
      ..close();
    final lower = Path()
      ..moveTo(center.dx, center.dy + 8)
      ..lineTo(right.dx, right.dy)
      ..lineTo(tail.dx, tail.dy)
      ..lineTo(left.dx, left.dy)
      ..close();

    canvas.drawShadow(upper, Colors.black, 6, false);
    canvas.drawPath(upper, Paint()..color = upperColor);
    canvas.drawPath(lower, Paint()..color = lowerColor);

    final tipDot = Paint()..color = tipColor;
    canvas.drawCircle(Offset(center.dx, center.dy - radius + 62), 5.5, tipDot);
  }

  @override
  bool shouldRepaint(covariant _NeedlePainter oldDelegate) {
    return oldDelegate.upperColor != upperColor ||
        oldDelegate.lowerColor != lowerColor ||
        oldDelegate.tipColor != tipColor;
  }
}
