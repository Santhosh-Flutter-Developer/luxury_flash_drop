// lib/ui/widgets/hold_to_secure_button.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum HoldButtonState { idle, holding, loading, success }

class HoldToSecureButton extends StatefulWidget {
  final VoidCallback onConfirmed;
  final HoldButtonState externalState;

  const HoldToSecureButton({
    super.key,
    required this.onConfirmed,
    required this.externalState,
  });

  @override
  State<HoldToSecureButton> createState() => _HoldToSecureButtonState();
}

class _HoldToSecureButtonState extends State<HoldToSecureButton>
    with TickerProviderStateMixin {
  // ── Controllers ────────────────────────────────────────────────────────────
  late final AnimationController _progressCtrl;
  late final AnimationController _snapBackCtrl;
  late final AnimationController _checkmarkCtrl;
  late final AnimationController _pulseCtrl;

  late final Animation<double> _progress;
  late final Animation<double> _snapBack;
  late final Animation<double> _checkmark;
  late final Animation<double> _pulse;

  HoldButtonState _localState = HoldButtonState.idle;
  static const _holdDuration = Duration(seconds: 2);
  static const _gold = Color(0xFFC9A84C);
  static const _green = Color(0xFF4CAF7A);
  static const _surface = Color(0xFF1C1C12);
  static const _surfaceDark = Color(0xFF111109);

  @override
  void initState() {
    super.initState();

    _progressCtrl = AnimationController(vsync: this, duration: _holdDuration);
    _snapBackCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _checkmarkCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);

    _progress = CurvedAnimation(parent: _progressCtrl, curve: Curves.linear);
    _snapBack = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _snapBackCtrl, curve: Curves.easeOut),
    );
    _checkmark = CurvedAnimation(
        parent: _checkmarkCtrl, curve: Curves.easeInOut);
    _pulse = Tween<double>(begin: 0.4, end: 1.0).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _progressCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && _localState == HoldButtonState.holding) {
        _onHoldComplete();
      }
    });
  }

  @override
  void didUpdateWidget(HoldToSecureButton old) {
    super.didUpdateWidget(old);
    if (widget.externalState != old.externalState) {
      if (widget.externalState == HoldButtonState.success) {
        setState(() => _localState = HoldButtonState.success);
        _checkmarkCtrl.forward(from: 0);
      } else if (widget.externalState == HoldButtonState.idle &&
          _localState == HoldButtonState.success) {
        _resetAll();
      } else if (widget.externalState == HoldButtonState.loading) {
        setState(() => _localState = HoldButtonState.loading);
      }
    }
  }

  void _onPointerDown() {
    if (_localState != HoldButtonState.idle) return;
    HapticFeedback.mediumImpact();
    setState(() => _localState = HoldButtonState.holding);
    _snapBackCtrl.stop();
    _progressCtrl.forward(from: _progressCtrl.value);
  }

  void _onPointerUp() {
    if (_localState != HoldButtonState.holding) return;
    final currentVal = _progressCtrl.value;
    _progressCtrl.stop();
    setState(() => _localState = HoldButtonState.idle);

    // Snap back
    _snapBackCtrl.addListener(() {
      // drive progress backwards
    });
    _progressCtrl.animateTo(0,
        duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
  }

  void _onHoldComplete() {
    HapticFeedback.heavyImpact();
    setState(() => _localState = HoldButtonState.loading);
    widget.onConfirmed();
  }

  void _resetAll() {
    _progressCtrl.reset();
    _checkmarkCtrl.reset();
    setState(() => _localState = HoldButtonState.idle);
  }

  @override
  void dispose() {
    _progressCtrl.dispose();
    _snapBackCtrl.dispose();
    _checkmarkCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTapDown: (_) => _onPointerDown(),
          onTapUp: (_) => _onPointerUp(),
          onTapCancel: _onPointerUp,
          onLongPressStart: (_) => _onPointerDown(),
          onLongPressEnd: (_) => _onPointerUp(),
          child: SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // ── Outer ring (track + progress) ──────────────────────────
                AnimatedBuilder(
                  animation: _progressCtrl,
                  builder: (_, __) => CustomPaint(
                    size: const Size(200, 200),
                    painter: _RingPainter(
                      progress: _progressCtrl.value,
                      state: _localState,
                    ),
                  ),
                ),

                // ── Inner button ────────────────────────────────────────────
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 156,
                  height: 156,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _localState == HoldButtonState.success
                        ? const Color(0xFF0A1810)
                        : _localState == HoldButtonState.holding
                            ? _surfaceDark
                            : _surface,
                    border: Border.all(
                      color: _localState == HoldButtonState.success
                          ? _green
                          : _localState == HoldButtonState.holding
                              ? _gold
                              : _gold.withOpacity(0.45),
                      width: 0.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildIcon(),
                      const SizedBox(height: 6),
                      _buildLabel(),
                      const SizedBox(height: 2),
                      _buildSub(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _buildHint(),
      ],
    );
  }

  Widget _buildIcon() {
    return SizedBox(
      width: 36,
      height: 36,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: switch (_localState) {
          HoldButtonState.idle || HoldButtonState.holding => const Icon(
              Icons.lock_outline_rounded,
              key: ValueKey('lock'),
              color: _gold,
              size: 28,
            ),
          HoldButtonState.loading => SizedBox(
              key: const ValueKey('spinner'),
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: _gold,
                backgroundColor: _gold.withOpacity(0.15),
              ),
            ),
          HoldButtonState.success => AnimatedBuilder(
              animation: _checkmark,
              key: const ValueKey('check'),
              builder: (_, __) => CustomPaint(
                size: const Size(28, 28),
                painter: _CheckmarkPainter(_checkmark.value),
              ),
            ),
        },
      ),
    );
  }

  Widget _buildLabel() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Text(
        switch (_localState) {
          HoldButtonState.idle => 'HOLD TO SECURE',
          HoldButtonState.holding => 'SECURING...',
          HoldButtonState.loading => 'VERIFYING',
          HoldButtonState.success => 'SECURED',
        },
        key: ValueKey(_localState),
        style: TextStyle(
          fontSize: 10,
          letterSpacing: 1.8,
          fontFamily: 'DM Mono',
          color: _localState == HoldButtonState.success ? _green : const Color(0xFF9C9A82),
        ),
      ),
    );
  }

  Widget _buildSub() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Text(
        switch (_localState) {
          HoldButtonState.idle => '2 SEC TO CONFIRM',
          HoldButtonState.holding => 'HOLD STEADY',
          HoldButtonState.loading => 'CHECKING INVENTORY',
          HoldButtonState.success => 'PURCHASE CONFIRMED',
        },
        key: ValueKey('sub_${_localState}'),
        style: TextStyle(
          fontSize: 9,
          letterSpacing: 1.2,
          fontFamily: 'DM Mono',
          color: _localState == HoldButtonState.success
              ? _green.withOpacity(0.7)
              : const Color(0xFF5C5A4A),
        ),
      ),
    );
  }

  Widget _buildHint() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Text(
        switch (_localState) {
          HoldButtonState.idle => 'HOLD BUTTON · CONFIRM PURCHASE',
          HoldButtonState.holding => 'RELEASE TO CANCEL',
          HoldButtonState.loading => 'CONFIRMING WITH VAULT...',
          HoldButtonState.success => 'YOUR PIECE IS RESERVED · ENJOY',
        },
        key: ValueKey('hint_${_localState}'),
        style: const TextStyle(
          fontSize: 9,
          letterSpacing: 1.6,
          fontFamily: 'DM Mono',
          color: Color(0xFF5C5A4A),
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// ── Progress Ring Painter ──────────────────────────────────────────────────
class _RingPainter extends CustomPainter {
  final double progress;
  final HoldButtonState state;

  static const _gold = Color(0xFFC9A84C);
  static const _green = Color(0xFF4CAF7A);
  static const _track = Color(0x1FC9A84C);

  const _RingPainter({required this.progress, required this.state});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    const strokeW = 2.0;

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = _track
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW,
    );

    if (progress <= 0) return;

    // Progress arc
    final color = state == HoldButtonState.success ? _green : _gold;
    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5707963267948966, // -π/2 (top)
      progress * 2 * 3.141592653589793,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.state != state;
}

// ── Checkmark Painter ──────────────────────────────────────────────────────
class _CheckmarkPainter extends CustomPainter {
  final double progress;
  static const _green = Color(0xFF4CAF7A);

  const _CheckmarkPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _green
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2 - 1,
      Paint()
        ..color = _green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Checkmark path
    final path = Path();
    path.moveTo(size.width * 0.25, size.height * 0.52);
    path.lineTo(size.width * 0.45, size.height * 0.70);
    path.lineTo(size.width * 0.78, size.height * 0.34);

    final totalLen = _pathLength(path);
    final metrics = path.computeMetrics();
    final drawLen = progress * totalLen;

    for (final metric in metrics) {
      final drawn = metric.extractPath(0, drawLen.clamp(0, metric.length));
      canvas.drawPath(drawn, paint);
    }
  }

  double _pathLength(Path path) {
    double len = 0;
    for (final m in path.computeMetrics()) {
      len += m.length;
    }
    return len;
  }

  @override
  bool shouldRepaint(_CheckmarkPainter old) => old.progress != progress;
}
