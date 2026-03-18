// lib/ui/widgets/price_chart_painter.dart
import 'package:flutter/material.dart';
import '../../domain/models.dart';

class PriceChartPainter extends CustomPainter {
  final List<BidPoint> historical;
  final List<BidPoint> live;

  PriceChartPainter({required this.historical, required this.live});

  static const _gold = Color(0xFFC9A84C);
  static const _green = Color(0xFF4CAF7A);
  static const _gridColor = Color(0x12C9A84C);
  static const _labelColor = Color(0xFF5C5A4A);

  @override
  void paint(Canvas canvas, Size size) {
    final all = [...historical, ...live];
    if (all.length < 2) return;

    const pad = EdgeInsets.fromLTRB(64, 16, 20, 28);
    final plotW = size.width - pad.left - pad.right;
    final plotH = size.height - pad.top - pad.bottom;

    final prices = all.map((p) => p.price).toList();
    final minV = prices.reduce((a, b) => a < b ? a : b) * 0.997;
    final maxV = prices.reduce((a, b) => a > b ? a : b) * 1.003;
    final range = maxV - minV;

    double toX(int index, int total) =>
        pad.left + (index / (total - 1)) * plotW;
    double toY(double val) =>
        pad.top + plotH - ((val - minV) / range) * plotH;

    // ── Grid lines ──────────────────────────────────────────────────────────
    final gridPaint = Paint()
      ..color = _gridColor
      ..strokeWidth = 0.5;

    final labelStyle = TextStyle(
      fontSize: 9,
      color: _labelColor,
      fontFamily: 'DM Mono',
      letterSpacing: 0.5,
    );

    for (int i = 0; i <= 4; i++) {
      final y = pad.top + (i / 4) * plotH;
      canvas.drawLine(Offset(pad.left, y), Offset(size.width - pad.right, y), gridPaint);

      final val = maxV - (i / 4) * range;
      final label = '\$${(val / 100).round() * 100}';
      _drawText(canvas, label, Offset(pad.left - 6, y - 5), labelStyle, TextAlign.right);
    }

    // ── X-axis labels ────────────────────────────────────────────────────────
    const xLabels = ['–5d', '–4d', '–3d', '–2d', '–1d', 'NOW'];
    for (int i = 0; i < xLabels.length; i++) {
      final x = pad.left + (i / (xLabels.length - 1)) * plotW;
      _drawText(
        canvas,
        xLabels[i],
        Offset(x, size.height - 10),
        labelStyle,
        TextAlign.center,
      );
    }

    // ── Historical: gradient fill + gold line ────────────────────────────────
    if (historical.length > 1) {
      final histPath = Path();
      histPath.moveTo(toX(0, historical.length), toY(historical[0].price));
      for (int i = 1; i < historical.length; i++) {
        final x0 = toX(i - 1, historical.length);
        final x1 = toX(i, historical.length);
        final y0 = toY(historical[i - 1].price);
        final y1 = toY(historical[i].price);
        final cpx = (x0 + x1) / 2;
        histPath.cubicTo(cpx, y0, cpx, y1, x1, y1);
      }

      // Gradient fill
      final fillPath = Path.from(histPath);
      fillPath.lineTo(toX(historical.length - 1, historical.length), size.height - pad.bottom);
      fillPath.lineTo(toX(0, historical.length), size.height - pad.bottom);
      fillPath.close();

      final gradRect = Rect.fromLTWH(0, pad.top, size.width, plotH);
      final gradPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_gold.withOpacity(0.18), _gold.withOpacity(0.0)],
        ).createShader(gradRect);
      canvas.drawPath(fillPath, gradPaint);

      // Gold line
      final linePaint = Paint()
        ..color = _gold
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(histPath, linePaint);
    }

    // ── Live points: green line + pulsing dot ────────────────────────────────
    if (live.length > 1 && historical.isNotEmpty) {
      final histEnd = toX(historical.length - 1, historical.length);
      final liveLinePaint = Paint()
        ..color = _green
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final livePath = Path();
      // Connect from last historical point
      livePath.moveTo(histEnd, toY(historical.last.price));

      for (int i = 0; i < live.length; i++) {
        final frac = (historical.length - 1 + i) / (historical.length - 1 + live.length - 1);
        final x = pad.left + frac * plotW;
        final y = toY(live[i].price);
        if (i == 0) {
          livePath.lineTo(x, y);
        } else {
          final prevFrac = (historical.length - 1 + i - 1) /
              (historical.length - 1 + live.length - 1);
          final px = pad.left + prevFrac * plotW;
          final py = toY(live[i - 1].price);
          final cpx = (px + x) / 2;
          livePath.cubicTo(cpx, py, cpx, y, x, y);
        }
      }
      canvas.drawPath(livePath, liveLinePaint);

      // Dot at latest live point
      final lastFrac = (historical.length - 1 + live.length - 1) /
          (historical.length - 1 + live.length - 1);
      final dotX = pad.left + lastFrac * plotW;
      final dotY = toY(live.last.price);

      canvas.drawCircle(Offset(dotX, dotY), 7, Paint()..color = _green.withOpacity(0.2));
      canvas.drawCircle(Offset(dotX, dotY), 4, Paint()..color = _green);
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset,
      TextStyle style, TextAlign align) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: 50);
    tp.paint(canvas, offset - Offset(tp.width / 2, 0));
  }

  @override
  bool shouldRepaint(PriceChartPainter old) =>
      old.historical != historical || old.live != live;
}
