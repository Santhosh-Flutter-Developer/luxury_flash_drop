// lib/bloc/pdp_bloc.dart
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/price_repository.dart';
import '../data/history_isolate.dart';
import '../domain/models.dart';

// ════════════════════════════════════════════════════════════════════════════
// EVENTS
// ════════════════════════════════════════════════════════════════════════════
abstract class PdpEvent extends Equatable {
  const PdpEvent();
  @override
  List<Object?> get props => [];
}

class PdpStarted extends PdpEvent {
  final LuxuryProduct product;
  const PdpStarted(this.product);
  @override
  List<Object?> get props => [product];
}

class PdpPriceTickReceived extends PdpEvent {
  final PriceTick tick;
  const PdpPriceTickReceived(this.tick);
  @override
  List<Object?> get props => [tick];
}

class PdpHistoryLoaded extends PdpEvent {
  final List<BidPoint> points;
  const PdpHistoryLoaded(this.points);
  @override
  List<Object?> get props => [points];
}

class PdpPurchaseConfirmed extends PdpEvent {
  const PdpPurchaseConfirmed();
}

// ════════════════════════════════════════════════════════════════════════════
// STATES
// ════════════════════════════════════════════════════════════════════════════
enum PurchaseStatus { idle, confirming, success }

class PdpState extends Equatable {
  final LuxuryProduct? product;
  final bool historyLoading;
  final List<BidPoint> historicalPoints;
  final List<BidPoint> livePoints;
  final double? currentPrice;
  final double? previousPrice;
  final int inventory;
  final double multiplier;
  final int bidVolume;
  final PurchaseStatus purchaseStatus;

  const PdpState({
    this.product,
    this.historyLoading = true,
    this.historicalPoints = const [],
    this.livePoints = const [],
    this.currentPrice,
    this.previousPrice,
    this.inventory = 100,
    this.multiplier = 1.0,
    this.bidVolume = 0,
    this.purchaseStatus = PurchaseStatus.idle,
  });

  PdpState copyWith({
    LuxuryProduct? product,
    bool? historyLoading,
    List<BidPoint>? historicalPoints,
    List<BidPoint>? livePoints,
    double? currentPrice,
    double? previousPrice,
    int? inventory,
    double? multiplier,
    int? bidVolume,
    PurchaseStatus? purchaseStatus,
  }) {
    return PdpState(
      product: product ?? this.product,
      historyLoading: historyLoading ?? this.historyLoading,
      historicalPoints: historicalPoints ?? this.historicalPoints,
      livePoints: livePoints ?? this.livePoints,
      currentPrice: currentPrice ?? this.currentPrice,
      previousPrice: previousPrice ?? this.previousPrice,
      inventory: inventory ?? this.inventory,
      multiplier: multiplier ?? this.multiplier,
      bidVolume: bidVolume ?? this.bidVolume,
      purchaseStatus: purchaseStatus ?? this.purchaseStatus,
    );
  }

  double? get priceDelta =>
      (currentPrice != null && previousPrice != null && previousPrice != 0)
          ? currentPrice! - previousPrice!
          : null;

  double? get deltaPercent => (priceDelta != null && previousPrice != null && previousPrice != 0)
      ? (priceDelta! / previousPrice!) * 100
      : null;

  bool get isPriceUp => (priceDelta ?? 0) >= 0;

  @override
  List<Object?> get props => [
        product,
        historyLoading,
        historicalPoints,
        livePoints,
        currentPrice,
        previousPrice,
        inventory,
        multiplier,
        bidVolume,
        purchaseStatus,
      ];
}

// ════════════════════════════════════════════════════════════════════════════
// BLOC
// ════════════════════════════════════════════════════════════════════════════
class PdpBloc extends Bloc<PdpEvent, PdpState> {
  final PriceRepository _repo;
  StreamSubscription<PriceTick>? _priceSub;
  int _tickCount = 0;

  PdpBloc({required PriceRepository repository})
      : _repo = repository,
        super(const PdpState()) {
    on<PdpStarted>(_onStarted);
    on<PdpPriceTickReceived>(_onPriceTick);
    on<PdpHistoryLoaded>(_onHistoryLoaded);
    on<PdpPurchaseConfirmed>(_onPurchaseConfirmed);
  }

  // ── Handlers ──────────────────────────────────────────────────────────────

  Future<void> _onStarted(PdpStarted event, Emitter<PdpState> emit) async {
    emit(state.copyWith(
      product: event.product,
      historyLoading: true,
      currentPrice: event.product.basePrice,
    ));

    // 1. Kick off isolate parse (non-blocking)
    parseHistoricalData().then((points) => add(PdpHistoryLoaded(points)));

    // 2. Subscribe to mock WebSocket stream
    await emit.forEach<PriceTick>(
      _repo.priceStream(event.product.basePrice),
      onData: (tick) {
        _tickCount++;
        add(PdpPriceTickReceived(tick));
        return state; // state updated in _onPriceTick
      },
    );
  }

  void _onPriceTick(PdpPriceTickReceived event, Emitter<PdpState> emit) {
    final tick = event.tick;
    final newLive = [...state.livePoints];
    newLive.add(BidPoint(time: tick.timestamp, price: tick.price));
    if (newLive.length > 60) newLive.removeAt(0);

    emit(state.copyWith(
      previousPrice: state.currentPrice,
      currentPrice: tick.price,
      inventory: tick.remainingInventory,
      multiplier: tick.demandMultiplier,
      bidVolume: 42380 + _tickCount * 17,
      livePoints: newLive,
    ));
  }

  void _onHistoryLoaded(PdpHistoryLoaded event, Emitter<PdpState> emit) {
    emit(state.copyWith(
      historicalPoints: event.points,
      historyLoading: false,
    ));
  }

  Future<void> _onPurchaseConfirmed(
      PdpPurchaseConfirmed event, Emitter<PdpState> emit) async {
    emit(state.copyWith(purchaseStatus: PurchaseStatus.confirming));
    await Future.delayed(const Duration(milliseconds: 1800));
    emit(state.copyWith(purchaseStatus: PurchaseStatus.success));
    await Future.delayed(const Duration(seconds: 4));
    emit(state.copyWith(purchaseStatus: PurchaseStatus.idle));
  }

  @override
  Future<void> close() {
    _priceSub?.cancel();
    _repo.dispose();
    return super.close();
  }
}
