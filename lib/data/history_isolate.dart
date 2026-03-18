// lib/data/history_isolate.dart
import 'dart:isolate';
import 'dart:math';
import '../domain/models.dart';

// ── Entry point for the Isolate ──────────────────────────────────────────────
// This function runs in a separate isolate — zero UI jank guaranteed.
Future<List<BidPoint>> parseHistoricalData() async {
  return await Isolate.run(_heavyParse);
}

// The actual heavy work — simulates parsing a 50,000-line JSON payload.
List<BidPoint> _heavyParse() {
  final random = Random(42);
  final now = DateTime.now();

  // ── Step 1: Generate raw "JSON rows" (simulates deserialisation) ──────────
  final rawRows = <Map<String, dynamic>>[];
  double price = 19500;

  for (int i = 0; i < 50000; i++) {
    price += (random.nextDouble() - 0.46) * 120;
    price = price.clamp(16000, 28000);
    rawRows.add({
      'timestamp': now
          .subtract(Duration(minutes: (50000 - i) * 3))
          .toIso8601String(),
      'bid': price.toStringAsFixed(2),
      'ask': (price + random.nextDouble() * 80).toStringAsFixed(2),
      'volume': random.nextInt(500),
      'exchange': i % 3 == 0 ? 'CHRONO_X' : i % 3 == 1 ? 'VAULT_PRO' : 'MERIDIAN',
      'verified': i % 7 != 0,
    });
  }

  // ── Step 2: Filter, validate & format (simulates heavy transformation) ────
  final filtered = rawRows
      .where((r) => r['verified'] == true)
      .map((r) {
        final ts = DateTime.parse(r['timestamp'] as String);
        final bid = double.parse(r['bid'] as String);
        return BidPoint(time: ts, price: bid);
      })
      .toList();

  // ── Step 3: Downsample to 300 display points ─────────────────────────────
  final step = filtered.length ~/ 300;
  final downsampled = <BidPoint>[];
  for (int i = 0; i < filtered.length; i += step) {
    downsampled.add(filtered[i]);
    if (downsampled.length >= 300) break;
  }

  return downsampled;
}
