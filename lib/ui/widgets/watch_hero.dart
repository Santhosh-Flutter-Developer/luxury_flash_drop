// lib/ui/widgets/watch_hero.dart
import 'package:flutter/material.dart';

class WatchHero extends StatelessWidget {
  const WatchHero({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111109),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0x2EC9A84C), width: 0.5),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: CustomPaint(
            size: const Size(220, 260),
            painter: _WatchPainter(),
          ),
        ),
      ),
    );
  }
}

class _WatchPainter extends CustomPainter {
  static const gold = Color(0xFFC9A84C);
  static const goldDim = Color(0xFF8A6B28);
  static const bg = Color(0xFF0A0A08);
  static const surface = Color(0xFF1A1A14);
  static const surface2 = Color(0xFF111109);
  static const dial = Color(0xFF080808);
  static const white = Color(0xFFF0EDD8);
  static const red = Color(0xFFCF5252);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    Paint p(Color c, {bool stroke = false, double sw = 1}) => Paint()
      ..color = c
      ..style = stroke ? PaintingStyle.stroke : PaintingStyle.fill
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round;

    // ── Strap top ──────────────────────────────────────────────────────────
    final strapTop = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 24, 8, 48, 58), const Radius.circular(6));
    canvas.drawRRect(strapTop, p(const Color(0xFF141410)));
    canvas.drawRRect(strapTop, p(gold, stroke: true, sw: 0.6));
    for (int i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(cx - 17, 18 + i * 8, 34, 2), const Radius.circular(1)),
        p(const Color(0xFF1C1C12)),
      );
    }

    // ── Case ────────────────────────────────────────────────────────────────
    final caseRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 56, 58, 112, 140), const Radius.circular(30));
    canvas.drawRRect(caseRect, p(surface));
    canvas.drawRRect(caseRect, p(gold, stroke: true, sw: 1.0));

    // ── Bezel ───────────────────────────────────────────────────────────────
    canvas.drawCircle(Offset(cx, cy), 64, p(surface2));
    canvas.drawCircle(Offset(cx, cy), 64, p(gold, stroke: true, sw: 1.5));
    canvas.drawCircle(Offset(cx, cy), 58, p(const Color(0xFF0D0D0B)));
    canvas.drawCircle(Offset(cx, cy), 58, p(goldDim, stroke: true, sw: 0.4));

    // Bezel tick marks
    const ticks = [0, 45, 90, 135, 180, 225, 270, 315];
    for (final deg in ticks) {
      final rad = deg * 3.14159 / 180;
      final inner = 52.0;
      final outer = 58.0;
      canvas.drawLine(
        Offset(cx + inner * _cos(rad), cy + inner * _sin(rad)),
        Offset(cx + outer * _cos(rad), cy + outer * _sin(rad)),
        p(gold, stroke: true, sw: 0.8),
      );
    }

    // ── Dial ────────────────────────────────────────────────────────────────
    canvas.drawCircle(Offset(cx, cy), 52, p(dial));

    // ── Hour markers ─────────────────────────────────────────────────────────
    final markerPositions = [
      const Offset(0, -1), // 12
      const Offset(1, 0), // 3
      const Offset(0, 1), // 6
      const Offset(-1, 0), // 9
    ];
    for (final pos in markerPositions) {
      final mx = cx + pos.dx * 38;
      final my = cy + pos.dy * 38;
      final isHoriz = pos.dx != 0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          isHoriz
              ? Rect.fromCenter(center: Offset(mx, my), width: 12, height: 5)
              : Rect.fromCenter(center: Offset(mx, my), width: 5, height: 12),
          const Radius.circular(1),
        ),
        p(gold),
      );
    }

    // ── Subdial ──────────────────────────────────────────────────────────────
    canvas.drawCircle(Offset(cx, cy + 20), 10, p(const Color(0xFF0D0D0B)));
    canvas.drawCircle(Offset(cx, cy + 20), 10, p(const Color(0xFF1C1C12), stroke: true, sw: 0.5));

    // ── Hands ────────────────────────────────────────────────────────────────
    // Hour hand
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx, cy - 32),
      p(white, stroke: true, sw: 3),
    );
    // Minute hand
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + 24, cy - 12),
      p(white, stroke: true, sw: 2.5),
    );
    // Second hand
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx - 16, cy + 18),
      p(red, stroke: true, sw: 1.5),
    );
    // Crown jewel
    canvas.drawCircle(Offset(cx, cy), 3.5, p(gold));
    canvas.drawCircle(Offset(cx, cy), 1.5, p(dial));

    // ── Crown ────────────────────────────────────────────────────────────────
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(cx + 54, cy - 10, 14, 20), const Radius.circular(3)),
      p(surface),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(cx + 54, cy - 10, 14, 20), const Radius.circular(3)),
      p(goldDim, stroke: true, sw: 0.7),
    );

    // ── Strap bottom ─────────────────────────────────────────────────────────
    final strapBot = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 24, 196, 48, 56), const Radius.circular(6));
    canvas.drawRRect(strapBot, p(const Color(0xFF141410)));
    canvas.drawRRect(strapBot, p(gold, stroke: true, sw: 0.6));
    for (int i = 0; i < 2; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(cx - 17, 216 + i * 8, 34, 2), const Radius.circular(1)),
        p(const Color(0xFF1C1C12)),
      );
    }
  }

  double _cos(double rad) => (rad == 0 ? 1 : (rad == 1.5708 ? 0 : (rad == 3.14159 ? -1 : (rad == 4.71239 ? 0 : _cosCalc(rad)))));
  double _sin(double rad) => _sinCalc(rad);
  double _cosCalc(double r) {
    double result = 1.0;
    double term = 1.0;
    for (int i = 1; i <= 10; i++) {
      term *= -r * r / (2 * i * (2 * i - 1));
      result += term;
    }
    return result;
  }
  double _sinCalc(double r) {
    double result = r;
    double term = r;
    for (int i = 1; i <= 10; i++) {
      term *= -r * r / ((2 * i + 1) * 2 * i);
      result += term;
    }
    return result;
  }

  @override
  bool shouldRepaint(_WatchPainter old) => false;
}
