// lib/domain/models.dart
import 'package:equatable/equatable.dart';

// ── Price Tick (emitted by mock WebSocket) ──────────────────────────────────
class PriceTick extends Equatable {
  final double price;
  final int remainingInventory;
  final double demandMultiplier;
  final DateTime timestamp;

  const PriceTick({
    required this.price,
    required this.remainingInventory,
    required this.demandMultiplier,
    required this.timestamp,
  });

  @override
  List<Object> get props => [price, remainingInventory, demandMultiplier, timestamp];
}

// ── Historical Bid Point (parsed in Isolate) ────────────────────────────────
class BidPoint extends Equatable {
  final DateTime time;
  final double price;

  const BidPoint({required this.time, required this.price});

  @override
  List<Object> get props => [time, price];
}

// ── Product ─────────────────────────────────────────────────────────────────
class LuxuryProduct extends Equatable {
  final String ref;
  final String name;
  final String subtitle;
  final String edition;
  final double retailMsrp;
  final double basePrice;
  final Map<String, String> specs;

  const LuxuryProduct({
    required this.ref,
    required this.name,
    required this.subtitle,
    required this.edition,
    required this.retailMsrp,
    required this.basePrice,
    required this.specs,
  });

  @override
  List<Object> get props => [ref];
}
