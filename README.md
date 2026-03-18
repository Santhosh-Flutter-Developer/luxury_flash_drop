# ⌚ MERIDIAN — Flash Drop PDP
> Luxury Flash Drop Product Detail Page · Flutter + BLoC + Isolates

A production-grade Flutter implementation of a real-time luxury item PDP with live price streaming, isolate-based data parsing, custom canvas chart, and a multi-state animated purchase button.

---

## 🏗 Architecture

```
lib/
├── main.dart                        # App entry + RepositoryProvider
├── domain/
│   └── models.dart                  # PriceTick, BidPoint, LuxuryProduct
├── data/
│   ├── price_repository.dart        # Mock WebSocket stream (800ms ticks)
│   └── history_isolate.dart         # 50k-line parse via Isolate.run()
├── bloc/
│   └── pdp_bloc.dart                # Events · States · BLoC
└── ui/
    ├── pages/
    │   └── pdp_page.dart            # Layout + BlocBuilder consumers
    └── widgets/
        ├── price_chart_painter.dart  # CustomPainter FinTech chart
        ├── hold_to_secure_button.dart# 3-state animated hold button
        └── watch_hero.dart           # CustomPainter watch illustration
```

---

## ✅ Requirements Coverage

| Requirement | Implementation |
|---|---|
| **BLoC state management** | `PdpBloc` with clean Events/States, `RepositoryProvider` for DI |
| **Domain / Data separation** | `models.dart` domain layer, `PriceRepository` data layer, BLoC as coordinator |
| **Mock WebSocket (800ms)** | `PriceRepository.priceStream()` — `Timer.periodic` emitting `PriceTick` |
| **Heavy JSON parse** | `history_isolate.dart` — `Isolate.run(_heavyParse)`: generates 50k rows, filters, formats, downsamples |
| **60+ FPS guarantee** | Isolate offloads CPU; `CustomPainter.shouldRepaint` minimizes redraws; `BlocBuilder.buildWhen` prevents unnecessary rebuilds |
| **Implicit price animation** | `AnimatedSwitcher` + `SlideTransition` with `ElasticOutCurve` — slides up/down based on direction |
| **CustomPainter chart** | `PriceChartPainter` — bezier curves, gradient fill, live green overlay, animated dot |
| **Hold to Secure button** | `HoldToSecureButton` — `AnimationController` progress ring, snap-back on release, loading spinner, checkmark draw |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Dart ≥ 3.0.0

### Run

```bash
cd flash_drop
flutter pub get
flutter run
```

### Platforms
Works on iOS, Android, macOS, Web, Windows, Linux.

For best experience run on a physical device or a simulator with `--profile` to verify frame budget:
```bash
flutter run --profile
```

---

## 🎨 Design System

| Token | Value |
|---|---|
| Primary Gold | `#C9A84C` |
| Background | `#0A0A08` |
| Surface | `#1C1C12` |
| Live Green | `#4CAF7A` |
| Danger Red | `#CF5252` |
| Font (UI) | DM Mono (Google Fonts) |
| Font (Display) | Cormorant Garamond (Google Fonts) |

---

## 📦 Dependencies

```yaml
flutter_bloc: ^8.1.3    # BLoC state management
equatable: ^2.0.5       # Value equality for Events/States
google_fonts: ^6.1.0    # DM Mono + Cormorant Garamond
```
