import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import '../../../../core/extensions/context_extensions.dart';

// ---- Brand ----
const _bg = Color(0xFF0B1020);
const _green = Color(0xFF16A34A);
const _purple = Color(0xFF7C5CFF);
const _ghost = Color(0xFFF4F7FF);
const _muted = Color(0xFFA8B2D1);
const _ink = Color(0xFF0B1020);

const _logoAsset = 'assets/images/remontada_logo.png';
const _logoAspect = 1536 / 1024; // عرض/ارتفاع الصورة الأصلية

// مكان الكورة جوه اللوجو (نسبة من العرض/الارتفاع)
const _cx = 1065 / 1536;
const _cy = 465 / 1024;
const _cr = 0.17; // نصف قطر الكورة كنسبة من عرض اللوجو

Color _a(Color c, double o) => c.withAlpha((o.clamp(0.0, 1.0) * 255).round());

/// شاشة الإقلاع: الكورة بتدخل من تحت، بتتحرك على منحنى الأخضر،
/// تضرب في قلب الـ R، وبعدها اللوجو بيتكوّن حواليها.
class RemontadaSplash extends StatefulWidget {
  const RemontadaSplash({super.key, required this.onFinished, this.initTasks});

  /// بتتنادى لما الأنيميشن + initTasks يخلصوا.
  final VoidCallback onFinished;

  /// تهيئة التطبيق أثناء الأنيميشن (Firebase / Supabase ...).
  /// لازم تتعامل مع أخطائها بنفسها.
  final Future<void> Function()? initTasks;

  @override
  State<RemontadaSplash> createState() => _RemontadaSplashState();
}

class _RemontadaSplashState extends State<RemontadaSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  Animation<double> _iv(double a, double b, [Curve k = Curves.linear]) =>
      CurvedAnimation(parent: _c, curve: Interval(a, b, curve: k));

  late final _flight = _iv(0.00, 0.46, Curves.easeInQuad);
  late final _impact = _iv(0.44, 0.68, Curves.easeOutCubic);
  late final _reveal = _iv(0.45, 0.76, Curves.easeInOutCubic);
  late final _ballFade = _iv(0.72, 0.82);
  late final _settle = _iv(0.45, 0.92, Curves.easeOutBack);
  late final _text = _iv(0.78, 1.00, Curves.easeOutCubic);

  bool _hit = false;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      if (!_hit && _c.value >= 0.46) {
        _hit = true;
        HapticFeedback.mediumImpact();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    await precacheImage(const AssetImage(_logoAsset), context);
    if (!mounted) return;
    FlutterNativeSplash.remove();

    final init = widget.initTasks?.call() ?? Future<void>.value();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
      await init;
    } else {
      await Future.wait([_c.forward(), init]);
    }
    if (mounted) widget.onFinished();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoW = math.min(size.width * 0.84, 520.0);
    final logoH = logoW / _logoAspect;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.44),
      width: logoW,
      height: logoH,
    );
    final localCenter = Offset(logoW * _cx, logoH * _cy);
    final maxR = math.sqrt(
      math.pow(math.max(localCenter.dx, logoW - localCenter.dx), 2) +
          math.pow(math.max(localCenter.dy, logoH - localCenter.dy), 2),
    );
    final ballCenter = Offset(rect.left + logoW * _cx, rect.top + logoH * _cy);

    return Scaffold(
      backgroundColor: _bg,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final settle = _settle.value;
          final t = _text.value;
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _GlowPainter(
                    center: ballCenter,
                    radius: logoW * _cr,
                    impact: _impact.value,
                    glow: _reveal.value,
                    logoW: logoW,
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: rect,
                child: Transform.scale(
                  scale: lerpDouble(0.93, 1.0, settle)!,
                  child: ClipPath(
                    clipper: _RevealClipper(
                      localCenter,
                      lerpDouble(0, maxR, _reveal.value)!,
                    ),
                    child: Image.asset(_logoAsset, fit: BoxFit.contain),
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _BallPainter(
                    rect: rect,
                    flight: _flight.value,
                    trail: 1 - _impact.value,
                    opacity: 1 - _ballFade.value,
                  ),
                ),
              ),
              Positioned(
                top: rect.bottom + 28,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, (1 - t) * 14),
                    child: Column(
                      children: [
                        Text(
                          context.l10n.splashTitle,
                          style: TextStyle(
                            color: _ghost,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: context.isRtl ? 0 : lerpDouble(6, 1.5, t),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: 110 * t,
                          height: 3,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            gradient: const LinearGradient(
                              colors: [_green, _purple],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          context.l10n.splashTagline,
                          style: const TextStyle(color: _muted, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RevealClipper extends CustomClipper<Path> {
  _RevealClipper(this.center, this.radius);
  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: center, radius: radius));

  @override
  bool shouldReclip(_RevealClipper o) =>
      o.radius != radius || o.center != center;
}

// مسار الكورة (إحداثيات نسبية لمستطيل اللوجو): من تحت الشمال لقلب الـ R
Offset _bez(Rect r, double t) {
  const p0 = Offset(-0.35, 1.25);
  const p1 = Offset(0.10, 1.05);
  const p2 = Offset(0.45, 0.72);
  const p3 = Offset(_cx, _cy);
  final u = 1 - t;
  final x = u * u * u * p0.dx +
      3 * u * u * t * p1.dx +
      3 * u * t * t * p2.dx +
      t * t * t * p3.dx;
  final y = u * u * u * p0.dy +
      3 * u * u * t * p1.dy +
      3 * u * t * t * p2.dy +
      t * t * t * p3.dy;
  return Offset(r.left + x * r.width, r.top + y * r.height);
}

class _GlowPainter extends CustomPainter {
  _GlowPainter({
    required this.center,
    required this.radius,
    required this.impact,
    required this.glow,
    required this.logoW,
  });
  final Offset center;
  final double radius, impact, glow, logoW;

  @override
  void paint(Canvas canvas, Size size) {
    if (glow > 0) {
      final rect = Rect.fromCircle(center: center, radius: logoW * 0.9);
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = RadialGradient(
            colors: [
              _a(_purple, 0.30 * glow),
              _a(_green, 0.10 * glow),
              _a(_bg, 0),
            ],
            stops: const [0, 0.45, 1],
          ).createShader(rect),
      );
    }
    if (impact > 0 && impact < 1) {
      canvas.drawCircle(
        center,
        radius * (1 + 2.4 * impact),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - impact) + 0.5
          ..color = _a(_green, 0.9 * (1 - impact)),
      );
      final k = (impact * 1.25 - 0.25).clamp(0.0, 1.0);
      if (k > 0 && k < 1) {
        canvas.drawCircle(
          center,
          radius * (1 + 3.2 * k),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4 * (1 - k) + 0.5
            ..color = _a(_purple, 0.8 * (1 - k)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GlowPainter o) => true;
}

class _BallPainter extends CustomPainter {
  _BallPainter({
    required this.rect,
    required this.flight,
    required this.trail,
    required this.opacity,
  });
  final Rect rect;
  final double flight, trail, opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (flight <= 0 || opacity <= 0) return;
    final ballR = rect.width * _cr;

    if (trail > 0) {
      for (var k = 12; k >= 1; k--) {
        final tt = flight - k * 0.022;
        if (tt <= 0) continue;
        canvas.drawCircle(
          _bez(rect, tt),
          ballR * lerpDouble(0.55, 1, tt)! * (1 - k * 0.04),
          Paint()
            ..color = _a(Color.lerp(_green, _purple, k / 12)!,
                (1 - k / 13) * 0.45 * trail)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
        );
      }
    }
    _drawBall(
      canvas,
      _bez(rect, flight),
      ballR * lerpDouble(0.55, 1, flight)!,
      flight * math.pi * 6,
      opacity,
    );
  }

  Path _poly(Offset c, double r, double rot) {
    final p = Path();
    for (var i = 0; i < 5; i++) {
      final a = rot + i * 2 * math.pi / 5;
      final o = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }

  void _drawBall(Canvas c, Offset o, double r, double rot, double opacity) {
    c.save();
    c.translate(o.dx, o.dy);
    c.saveLayer(
      Rect.fromCircle(center: Offset.zero, radius: r * 1.2),
      Paint()..color = Color.fromRGBO(255, 255, 255, opacity.clamp(0.0, 1.0)),
    );
    final circle = Rect.fromCircle(center: Offset.zero, radius: r);
    c.save();
    c.clipPath(Path()..addOval(circle));
    c.drawRect(
      circle,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Colors.white, Color(0xFFD6D6F2)],
        ).createShader(circle),
    );
    c.rotate(rot);
    final ink = Paint()..color = _ink;
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.06
      ..strokeCap = StrokeCap.round;
    c.drawPath(_poly(Offset.zero, r * 0.38, -math.pi / 2), ink);
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      c.drawLine(
        Offset(r * 0.38 * math.cos(a), r * 0.38 * math.sin(a)),
        Offset(r * 0.78 * math.cos(a), r * 0.78 * math.sin(a)),
        line,
      );
      final b = a + math.pi / 5;
      c.drawPath(
        _poly(Offset(r * 1.02 * math.cos(b), r * 1.02 * math.sin(b)),
            r * 0.4, b + math.pi),
        ink,
      );
    }
    c.restore();
    c.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.07
        ..color = _ink,
    );
    c.restore();
    c.restore();
  }

  @override
  bool shouldRepaint(_BallPainter o) => true;
}
