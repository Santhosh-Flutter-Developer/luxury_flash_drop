// lib/ui/pages/pdp_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/pdp_bloc.dart';
import '../../domain/models.dart';
import '../widgets/price_chart_painter.dart';
import '../widgets/hold_to_secure_button.dart';
import '../widgets/watch_hero.dart';

class PdpPage extends StatelessWidget {
  final LuxuryProduct product;
  const PdpPage({super.key, required this.product});

  // ── Theme constants ────────────────────────────────────────────────────────
  static const _gold = Color(0xFFC9A84C);
  static const _goldDim = Color(0xFF8A6B28);
  static const _bg = Color(0xFF0A0A08);
  static const _bg2 = Color(0xFF111109);
  static const _surface = Color(0xFF1C1C12);
  static const _border = Color(0x2EC9A84C);
  static const _borderHi = Color(0x73C9A84C);
  static const _text = Color(0xFFF0EDD8);
  static const _text2 = Color(0xFF9C9A82);
  static const _text3 = Color(0xFF5C5A4A);
  static const _green = Color(0xFF4CAF7A);
  static const _red = Color(0xFFCF5252);

  TextStyle get _mono => GoogleFonts.dmMono();
  TextStyle get _serif => GoogleFonts.cormorantGaramond();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PdpBloc(repository: context.read())
        ..add(PdpStarted(product)),
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: LayoutBuilder(builder: (ctx, constraints) {
                  final wide = constraints.maxWidth > 800;
                  return wide ? _buildWideLayout() : _buildNarrowLayout();
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _border, width: 0.5)),
        color: Color(0xEB0A0A08),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'MERIDIAN',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 22, fontWeight: FontWeight.w300,
              color: _gold, letterSpacing: 3,
            ),
          ),
          _LiveBadge(mono: _mono),
        ],
      ),
    );
  }

  // ── Wide (tablet/desktop) ──────────────────────────────────────────────────
  Widget _buildWideLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _LeftPanel(product: product, mono: _mono, serif: _serif)),
        const VerticalDivider(color: _border, width: 0.5, thickness: 0.5),
        SizedBox(width: 440, child: _RightPanel(product: product, mono: _mono, serif: _serif)),
      ],
    );
  }

  // ── Narrow (phone) ─────────────────────────────────────────────────────────
  Widget _buildNarrowLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _LeftPanel(product: product, mono: _mono, serif: _serif),
          const Divider(color: _border, thickness: 0.5, height: 0.5),
          _RightPanel(product: product, mono: _mono, serif: _serif),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// LEFT PANEL
// ════════════════════════════════════════════════════════════════════════════
class _LeftPanel extends StatelessWidget {
  final LuxuryProduct product;
  final TextStyle mono, serif;

  static const _gold = Color(0xFFC9A84C);
  static const _text = Color(0xFFF0EDD8);
  static const _text2 = Color(0xFF9C9A82);
  static const _text3 = Color(0xFF5C5A4A);
  static const _green = Color(0xFF4CAF7A);
  static const _red = Color(0xFFCF5252);
  static const _bg2 = Color(0xFF111109);
  static const _bg3 = Color(0xFF18180F);
  static const _border = Color(0x2EC9A84C);

  const _LeftPanel({required this.product, required this.mono, required this.serif});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(),
          const SizedBox(height: 24),
          const WatchHero(),
          const SizedBox(height: 24),
          _buildStatsRow(),
          const SizedBox(height: 24),
          _buildChartSection(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(product.ref, style: mono.copyWith(fontSize: 9, letterSpacing: 2.5, color: _text3)),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: GoogleFonts.cormorantGaramond(fontSize: 52, fontWeight: FontWeight.w300, color: _text, height: 1.05),
            children: [
              TextSpan(text: '${product.name}\n'),
              TextSpan(
                text: product.subtitle,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 52, fontWeight: FontWeight.w300,
                  fontStyle: FontStyle.italic, color: _gold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(product.edition, style: mono.copyWith(fontSize: 10, letterSpacing: 2, color: _text2)),
      ],
    );
  }

  Widget _buildStatsRow() {
    return BlocBuilder<PdpBloc, PdpState>(
      buildWhen: (a, b) => a.bidVolume != b.bidVolume || a.currentPrice != b.currentPrice,
      builder: (_, state) {
        final delta = state.currentPrice != null
            ? ((state.currentPrice! - product.basePrice) / product.basePrice * 100)
            : 0.0;
        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: _border, width: 0.5),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              _StatCell(label: 'RETAIL MSRP', value: '\$${_fmt(product.retailMsrp.toInt())}', color: _gold, mono: mono),
              _vLine(),
              _StatCell(label: 'BID VOLUME', value: _fmt(state.bidVolume), mono: mono),
              _vLine(),
              _StatCell(
                label: '24H DELTA',
                value: '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)}%',
                color: delta >= 0 ? _green : _red,
                mono: mono,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _vLine() => Container(width: 0.5, height: 60, color: _border);

  Widget _buildChartSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('PRICE HISTORY · LIVE FEED', style: mono.copyWith(fontSize: 9, letterSpacing: 2, color: _text3)),
              Row(children: [
                _LegendDot(color: _gold, label: 'HISTORICAL', mono: mono),
                const SizedBox(width: 16),
                _LegendDot(color: _green, label: 'LIVE', mono: mono),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 12),
        BlocBuilder<PdpBloc, PdpState>(
          buildWhen: (a, b) =>
              a.historyLoading != b.historyLoading ||
              a.livePoints.length != b.livePoints.length,
          builder: (_, state) {
            return Container(
              height: 220,
              decoration: BoxDecoration(
                color: _bg3,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: _border, width: 0.5),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: PriceChartPainter(
                        historical: state.historicalPoints,
                        live: state.livePoints,
                      ),
                    ),
                  ),
                  if (state.historyLoading)
                    Container(
                      color: _bg3,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              width: 28, height: 28,
                              child: CircularProgressIndicator(strokeWidth: 1.5, color: _gold),
                            ),
                            const SizedBox(height: 12),
                            Text('PARSING MARKET DATA · ISOLATE',
                                style: mono.copyWith(fontSize: 9, letterSpacing: 1.8, color: _text3)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  String _fmt(int v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(v >= 10000 ? 0 : 1)}k';
    return v.toString();
  }
}

// ════════════════════════════════════════════════════════════════════════════
// RIGHT PANEL
// ════════════════════════════════════════════════════════════════════════════
class _RightPanel extends StatelessWidget {
  final LuxuryProduct product;
  final TextStyle mono, serif;

  static const _gold = Color(0xFFC9A84C);
  static const _goldDim = Color(0xFF8A6B28);
  static const _goldGlow = Color(0x26C9A84C);
  static const _text = Color(0xFFF0EDD8);
  static const _text2 = Color(0xFF9C9A82);
  static const _text3 = Color(0xFF5C5A4A);
  static const _green = Color(0xFF4CAF7A);
  static const _red = Color(0xFFCF5252);
  static const _border = Color(0x2EC9A84C);
  static const _bg2 = Color(0xFF111109);

  const _RightPanel({required this.product, required this.mono, required this.serif});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPriceBlock(),
          const SizedBox(height: 24),
          _buildInventorySection(),
          const SizedBox(height: 24),
          const Divider(color: _border, thickness: 0.5),
          const SizedBox(height: 24),
          _buildHoldButton(context),
          const SizedBox(height: 24),
          const Divider(color: _border, thickness: 0.5),
          const SizedBox(height: 24),
          _buildSpecs(),
        ],
      ),
    );
  }

  Widget _buildPriceBlock() {
    return BlocBuilder<PdpBloc, PdpState>(
      buildWhen: (a, b) =>
          a.currentPrice != b.currentPrice || a.multiplier != b.multiplier,
      builder: (_, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('LIVE MARKET PRICE', style: mono.copyWith(fontSize: 9, letterSpacing: 2.5, color: _text3)),
            const SizedBox(height: 8),
            _AnimatedPrice(price: state.currentPrice, isPriceUp: state.isPriceUp, mono: mono, serif: serif),
            const SizedBox(height: 6),
            if (state.priceDelta != null)
              Row(children: [
                Icon(
                  state.isPriceUp ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 12,
                  color: state.isPriceUp ? _green : _red,
                ),
                const SizedBox(width: 4),
                Text(
                  '${state.isPriceUp ? '+' : ''}\$${state.priceDelta!.abs().toStringAsFixed(0)} '
                  '(${state.deltaPercent!.abs().toStringAsFixed(2)}%)',
                  style: mono.copyWith(
                    fontSize: 11,
                    color: state.isPriceUp ? _green : _red,
                    letterSpacing: 0.5,
                  ),
                ),
              ]),
            const SizedBox(height: 10),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: _goldDim, width: 0.5),
                  color: _goldGlow,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  '×${state.multiplier.toStringAsFixed(2)} DEMAND',
                  style: mono.copyWith(fontSize: 10, letterSpacing: 1.5, color: _gold),
                ),
              ),
              const SizedBox(width: 8),
              Text('UPDATED 800ms', style: mono.copyWith(fontSize: 9, color: _text3, letterSpacing: 1)),
            ]),
          ],
        );
      },
    );
  }

  Widget _buildInventorySection() {
    return BlocBuilder<PdpBloc, PdpState>(
      buildWhen: (a, b) => a.inventory != b.inventory,
      builder: (_, state) {
        final pct = state.inventory / 100.0;
        final barColor = pct < 0.2 ? _red : pct < 0.4 ? const Color(0xFFE89B2A) : _gold;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('REMAINING INVENTORY', style: mono.copyWith(fontSize: 9, letterSpacing: 2, color: _text3)),
              Text('${state.inventory} / 100 UNITS', style: mono.copyWith(fontSize: 11, color: _text)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: pct),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeInOut,
                builder: (_, val, __) => LinearProgressIndicator(
                  value: val,
                  backgroundColor: const Color(0xFF242418),
                  color: barColor,
                  minHeight: 3,
                ),
              ),
            ),
            if (state.inventory <= 30) ...[
              const SizedBox(height: 8),
              Text(
                state.inventory <= 10
                    ? '⚠  CRITICAL — ${state.inventory} UNIT${state.inventory == 1 ? '' : 'S'} REMAINING'
                    : 'SELLING FAST — ${state.inventory} LEFT',
                style: mono.copyWith(fontSize: 9, letterSpacing: 1.2, color: _red),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildHoldButton(BuildContext context) {
    return BlocBuilder<PdpBloc, PdpState>(
      buildWhen: (a, b) => a.purchaseStatus != b.purchaseStatus,
      builder: (_, state) {
        return Center(
          child: HoldToSecureButton(
            externalState: switch (state.purchaseStatus) {
              PurchaseStatus.idle => HoldButtonState.idle,
              PurchaseStatus.confirming => HoldButtonState.loading,
              PurchaseStatus.success => HoldButtonState.success,
            },
            onConfirmed: () => context.read<PdpBloc>().add(const PdpPurchaseConfirmed()),
          ),
        );
      },
    );
  }

  Widget _buildSpecs() {
    final entries = product.specs.entries.toList();
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _border, width: 0.5),
      ),
      child: Column(
        children: List.generate(entries.length, (i) {
          final e = entries[i];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: i < entries.length - 1
                  ? const Border(bottom: BorderSide(color: _border, width: 0.5))
                  : null,
              color: i.isEven ? const Color(0xFF0F0F0A) : const Color(0xFF111109),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(e.key, style: mono.copyWith(fontSize: 9, letterSpacing: 1.8, color: _text3)),
                Text(e.value, style: mono.copyWith(fontSize: 12, color: _text2)),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ANIMATED PRICE — AnimatedSwitcher with TweenAnimationBuilder
// ════════════════════════════════════════════════════════════════════════════
class _AnimatedPrice extends StatefulWidget {
  final double? price;
  final bool isPriceUp;
  final TextStyle mono, serif;

  const _AnimatedPrice({this.price, required this.isPriceUp, required this.mono, required this.serif});

  @override
  State<_AnimatedPrice> createState() => _AnimatedPriceState();
}

class _AnimatedPriceState extends State<_AnimatedPrice> {
  static const _text = Color(0xFFF0EDD8);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, anim) {
          final offset = widget.isPriceUp
              ? Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
              : Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero);
          return SlideTransition(
            position: offset.animate(CurvedAnimation(
              parent: anim,
              curve: const ElasticOutCurve(0.85),
            )),
            child: FadeTransition(opacity: anim, child: child),
          );
        },
        child: Text(
          widget.price != null
              ? '\$${widget.price!.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}'
              : '\$—',
          key: ValueKey(widget.price?.toStringAsFixed(0)),
          style: GoogleFonts.cormorantGaramond(
            fontSize: 64,
            fontWeight: FontWeight.w300,
            color: _text,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// HELPER WIDGETS
// ════════════════════════════════════════════════════════════════════════════
class _LiveBadge extends StatefulWidget {
  final TextStyle mono;
  const _LiveBadge({required this.mono});

  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _pulse = Tween(begin: 0.3, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0x73C9A84C), width: 0.5),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, __) => Container(
              width: 6, height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color.fromRGBO(207, 82, 82, _pulse.value),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('FLASH DROP · LIVE',
              style: widget.mono.copyWith(fontSize: 10, letterSpacing: 2, color: const Color(0xFFC9A84C))),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label, value;
  final Color color;
  final TextStyle mono;

  const _StatCell({
    required this.label,
    required this.value,
    this.color = const Color(0xFFF0EDD8),
    required this.mono,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: mono.copyWith(fontSize: 9, letterSpacing: 2, color: const Color(0xFF5C5A4A))),
          const SizedBox(height: 6),
          Text(value, style: mono.copyWith(fontSize: 18, fontWeight: FontWeight.w300, color: color)),
        ]),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final TextStyle mono;
  const _LegendDot({required this.color, required this.label, required this.mono});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(width: 10, height: 1, color: color),
      const SizedBox(width: 6),
      Text(label, style: mono.copyWith(fontSize: 8, letterSpacing: 1.2, color: const Color(0xFF5C5A4A))),
    ]);
  }
}
