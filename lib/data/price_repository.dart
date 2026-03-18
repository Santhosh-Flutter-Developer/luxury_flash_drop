// lib/data/price_repository.dart
import 'dart:async';
import 'dart:math';
import '../domain/models.dart';

class PriceRepository {
  final _random = Random();
  StreamController<PriceTick>? _controller;
  Timer? _timer;

  double _multiplier = 1.0;
  int _inventory = 100;
  double _currentPrice = 21800;

  // ── Mock WebSocket Stream ────────────────────────────────────────────────
  Stream<PriceTick> priceStream(double basePrice) {
    _controller = StreamController<PriceTick>.broadcast();

    _timer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      _multiplier = (_multiplier + (_random.nextDouble() - 0.48) * 0.06)
          .clamp(0.8, 2.4);

      final noise = (_random.nextDouble() - 0.5) * 340;
      _currentPrice = (basePrice * _multiplier + noise).clamp(16000, 32000);

      if (_random.nextDouble() < 0.15 && _inventory > 1) {
        _inventory -= _random.nextInt(3) + 1;
        _inventory = _inventory.clamp(1, 100);
      }

      _controller!.add(PriceTick(
        price: _currentPrice,
        remainingInventory: _inventory,
        demandMultiplier: _multiplier,
        timestamp: DateTime.now(),
      ));
    });

    return _controller!.stream;
  }

  void dispose() {
    _timer?.cancel();
    _controller?.close();
  }
}

// ── Product Repository ────────────────────────────────────────────────────
class ProductRepository {
  static LuxuryProduct get submarinerNocturne => const LuxuryProduct(
        ref: 'REF. 126610LN · EDITION 007 OF 100',
        name: 'Submariner',
        subtitle: 'Nocturne',
        edition: 'ROLEX SA · GENEVA · SWITZERLAND · 2024',
        retailMsrp: 14100,
        basePrice: 21800,
        specs: {
          'CASE': 'Oystersteel 40mm',
          'MOVEMENT': 'Cal. 3235 Auto',
          'BEZEL': 'Ceramic Unidirectional',
          'WATER RES.': '300m / 1000ft',
          'BRACELET': 'Oyster, Glidelock',
          'POWER RES.': '~70 Hours',
        },
      );
}
