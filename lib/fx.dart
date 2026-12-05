import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ui.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Guilloche "rose" — authentic mathematical port of the hypotrochoid engine in dan.js.
// Pre-generates exact N=450/350 golden curves for flawless floral symmetry.
// Renders with hardware GPU canvas transforms (zero CPU math per frame).
// ─────────────────────────────────────────────────────────────────────────────
class GuillocheRose extends StatefulWidget {
  final ValueNotifier<Offset>? tilt;
  final double opacity;
  const GuillocheRose({super.key, this.tilt, this.opacity = .08});
  @override
  State<GuillocheRose> createState() => _GuillocheRoseState();
}

class _GuillocheRoseState extends State<GuillocheRose> with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tilt = widget.tilt;
    return IgnorePointer(
      child: RepaintBoundary(
        child: Opacity(
          opacity: widget.opacity,
          child: CustomPaint(
            painter: _RosePainter(
              progress: _anim,
              tilt: tilt,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _RosePainter extends CustomPainter {
  final Animation<double> progress;
  final ValueNotifier<Offset>? tilt;

  static final Map<Size, Path> _cachedPaths = {};
  static final Map<Size, Path> _cachedInnerPaths = {};

  _RosePainter({required this.progress, this.tilt})
      : super(repaint: tilt == null ? progress : Listenable.merge([progress, tilt]));

  static (Path outer, Path inner) _getPaths(Size sz) {
    var outer = _cachedPaths[sz];
    var inner = _cachedInnerPaths[sz];
    if (outer != null && inner != null) {
      return (outer, inner);
    }

    if (_cachedPaths.length >= 8) {
      _cachedPaths.clear();
      _cachedInnerPaths.clear();
    }

    // Curve 1: R=90, r=34, d=44, N=450, k=2 (official website dan.js)
    outer = _buildPath(sz, 90, 34, 44, 450, 2);
    // Curve 2: R=86, r=26, d=34, N=350, k=2 (official website dan.js)
    inner = _buildPath(sz, 86, 26, 34, 350, 2);

    _cachedPaths[sz] = outer;
    _cachedInnerPaths[sz] = inner;
    return (outer, inner);
  }

  static Path _buildPath(Size sz, double R, double r, double d, int N, double k) {
    final tt = math.pi * 2 * r / k;
    final s = math.min(sz.width, sz.height) / 2 / (R + d) * .97;
    final q = (R - r) / r;
    final path = Path();
    for (var j = 0; j <= N; j++) {
      final u = j / N * tt;
      final px = (R - r) * math.cos(u) + d * math.cos(q * u);
      final py = (R - r) * math.sin(u) - d * math.sin(q * u);
      final x = sz.width / 2 + s * px;
      final y = sz.height / 2 + s * py;
      if (j == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final (outerPath, innerPath) = _getPaths(size);

    final p = progress.value;
    final t = tilt?.value ?? Offset.zero;

    canvas.save();
    canvas.translate(size.width / 2 + t.dx * 18, size.height / 2 + t.dy * 18);
    canvas.rotate(t.dx * 0.25);
    canvas.translate(-size.width / 2, -size.height / 2);

    final paintOuter = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..strokeJoin = StrokeJoin.round
      ..color = goldHi.withValues(alpha: 0.45);

    final paintInner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..strokeJoin = StrokeJoin.round
      ..color = gold.withValues(alpha: 0.25);

    if (p >= 0.999) {
      canvas.drawPath(outerPath, paintOuter);
      canvas.drawPath(innerPath, paintInner);
    } else {
      for (final metric in outerPath.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * p), paintOuter);
      }
      for (final metric in innerPath.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * p), paintInner);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_RosePainter old) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
// Photo card. Loads the real site photo if you drop it into assets/img/event/
// (summit.webp / mixer.webp, declared in pubspec); otherwise paints a scene.
// ─────────────────────────────────────────────────────────────────────────────
class PhotoCard extends StatelessWidget {
  final String kind; // 'summit' | 'mixer'
  final Offset? spot; // touch highlight in local coords
  final double radius;
  const PhotoCard(this.kind, {super.key, this.spot, this.radius = 22});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(fit: StackFit.expand, children: [
            Image.asset(
              'assets/img/event/$kind.webp',
              fit: BoxFit.cover,
              cacheWidth: 900,
              errorBuilder: (_, __, ___) => CustomPaint(painter: _ScenePainter(kind)),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0x99191C23)], stops: [.5, 1])),
            ),
            if (spot != null)
              IgnorePointer(
                child: CustomPaint(painter: _SpotPainter(spot!)),
              ),
          ]),
        ),
      );
}

class _SpotPainter extends CustomPainter {
  final Offset p;
  _SpotPainter(this.p);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = RadialGradient(colors: [Colors.white.withValues(alpha: .24), Colors.transparent]).createShader(Rect.fromCircle(center: p, radius: 130)),
    );
  }

  @override
  bool shouldRepaint(_SpotPainter o) => o.p != p;
}

class _ScenePainter extends CustomPainter {
  final String kind;
  _ScenePainter(this.kind);

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    final rnd = math.Random(kind == 'summit' ? 7 : 21);

    // sky / room
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: kind == 'summit' ? const [Color(0xFF3B4250), Color(0xFF232832)] : const [Color(0xFF5A4A33), Color(0xFF2B2A2E)],
        ).createShader(rect),
    );

    if (kind == 'summit') {
      // projector screen with growing bars
      final screen = RRect.fromRectAndRadius(Rect.fromLTWH(s.width * .18, s.height * .1, s.width * .64, s.height * .32), const Radius.circular(8));
      canvas.drawRRect(screen, Paint()..color = const Color(0xFF14171D));
      canvas.drawRRect(screen, Paint()..style = PaintingStyle.stroke..color = gold.withValues(alpha: .5)..strokeWidth = 1.2);
      for (var i = 0; i < 7; i++) {
        final bh = screen.height * (.2 + .13 * i);
        final bx = screen.left + 14 + i * (screen.width - 28) / 7;
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(bx, screen.bottom - 10 - bh, (screen.width - 28) / 7 - 6, bh), const Radius.circular(3)),
          Paint()..shader = goldGrad.createShader(Rect.fromLTWH(bx, screen.bottom - 10 - bh, 20, bh)),
        );
      }
      // light cones
      for (final x in [.15, .5, .85]) {
        final cone = Path()
          ..moveTo(s.width * x, 0)
          ..lineTo(s.width * (x - .22), s.height * .85)
          ..lineTo(s.width * (x + .22), s.height * .85)
          ..close();
        canvas.drawPath(cone, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [gold.withValues(alpha: .20), Colors.transparent]).createShader(rect));
      }
      // audience rows
      for (var row = 0; row < 3; row++) {
        final y = s.height * (.62 + row * .14);
        final scale = .8 + row * .22;
        for (var i = 0; i < 9; i++) {
          final x = (i + .5 + (row.isOdd ? .5 : 0)) * s.width / 9;
          _person(canvas, Offset(x, y), 11 * scale, Color.lerp(const Color(0xFF14171D), const Color(0xFF2B303A), rnd.nextDouble())!, rim: row == 0);
        }
      }
    } else {
      // warm bokeh + string lights
      for (var i = 0; i < 14; i++) {
        canvas.drawCircle(
          Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height * .5),
          6 + rnd.nextDouble() * 16,
          Paint()..color = goldHi.withValues(alpha: .05 + rnd.nextDouble() * .12),
        );
      }
      final wire = Path()..moveTo(0, s.height * .1);
      wire.quadraticBezierTo(s.width / 2, s.height * .3, s.width, s.height * .1);
      canvas.drawPath(wire, Paint()..style = PaintingStyle.stroke..color = Colors.white24..strokeWidth = 1);
      for (var i = 1; i < 9; i++) {
        final t = i / 9;
        final y = s.height * (.1 + .2 * 4 * t * (1 - t) * .5 + .0);
        canvas.drawCircle(Offset(s.width * t, y + 2), 8, Paint()..color = goldHi.withValues(alpha: .25));
        canvas.drawCircle(Offset(s.width * t, y + 2), 2.6, Paint()..color = goldHi);
      }
      // cluster of people
      final xs = [.18, .34, .5, .66, .82];
      for (var i = 0; i < xs.length; i++) {
        _person(canvas, Offset(s.width * xs[i], s.height * (.8 - (i.isEven ? .05 : 0))), 24 + (i == 2 ? 6 : 0), Color.lerp(const Color(0xFF1E2128), slate, i / 5)!, rim: true);
      }
    }
  }

  void _person(Canvas canvas, Offset base, double r, Color body, {bool rim = false}) {
    final shoulders = Path()
      ..moveTo(base.dx - r * 1.5, base.dy + r * 3)
      ..quadraticBezierTo(base.dx - r * 1.5, base.dy + r * .9, base.dx, base.dy + r * .8)
      ..quadraticBezierTo(base.dx + r * 1.5, base.dy + r * .9, base.dx + r * 1.5, base.dy + r * 3)
      ..close();
    canvas.drawPath(shoulders, Paint()..color = body);
    canvas.drawCircle(base, r, Paint()..color = body);
    if (rim) {
      final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = gold.withValues(alpha: .55);
      canvas.drawArc(Rect.fromCircle(center: base, radius: r), math.pi * 1.1, math.pi * .8, false, p);
    }
  }

  @override
  bool shouldRepaint(_ScenePainter o) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero stage: layered photos + glass chips with perspective tilt, parallax,
// touch light-spot — the website's `.stage`.
// Zero continuous idle CPU usage.
// ─────────────────────────────────────────────────────────────────────────────
class HeroStage extends StatefulWidget {
  final ValueNotifier<Offset> tilt; // shared with the rose behind the hero
  const HeroStage({super.key, required this.tilt});
  @override
  State<HeroStage> createState() => _HeroStageState();
}

class _HeroStageState extends State<HeroStage> with SingleTickerProviderStateMixin {
  late final AnimationController _back = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  Offset _from = Offset.zero;
  Offset? _spot; // in stage coordinates

  @override
  void initState() {
    super.initState();
    _back.addListener(() {
      widget.tilt.value = Offset.lerp(_from, Offset.zero, Curves.easeOutCubic.transform(_back.value))!;
    });
  }

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _move(Offset p, Size s) {
    _back.stop();
    widget.tilt.value = Offset((p.dx / s.width - .5).clamp(-.5, .5).toDouble(), (p.dy / s.height - .5).clamp(-.5, .5).toDouble());
    setState(() => _spot = p);
  }

  void _release() {
    _from = widget.tilt.value;
    _back.forward(from: 0);
    setState(() => _spot = null);
  }

  Widget _layer(double depth, Widget child) => RepaintBoundary(
        child: AnimatedBuilder(
          animation: widget.tilt,
          child: child,
          builder: (_, ch) {
            final t = widget.tilt.value;
            final m = Matrix4.identity()
              ..setEntry(3, 2, .0011)
              ..setEntry(0, 3, t.dx * depth * 18)
              ..setEntry(1, 3, t.dy * depth * 18)
              ..rotateX(-t.dy * .22)
              ..rotateY(t.dx * .30);
            return Transform(alignment: Alignment.center, transform: m, child: ch);
          },
        ),
      );

  Widget _bob(double phase, Widget child) => child;

  Widget _chip(Widget big, String small) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xCC1D2129),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: gold.withValues(alpha: .4)),
            boxShadow: softShadow(.5),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [big, Text(small, style: sans(11))]),
        ),
      );

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 310,
        child: LayoutBuilder(builder: (_, box) {
          final w = box.maxWidth, h = box.maxHeight;
          final size = Size(w, h);
          return Listener(
            onPointerDown: (e) => _move(e.localPosition, size),
            onPointerMove: (e) => _move(e.localPosition, size),
            onPointerUp: (_) => _release(),
            onPointerCancel: (_) => _release(),
            child: Stack(clipBehavior: Clip.none, children: [
              // main photo
              Positioned(
                right: 0,
                top: 0,
                width: w * .8,
                height: h * .78,
                child: Reveal(
                  delay: const Duration(milliseconds: 500),
                  dy: 40,
                  child: _layer(
                    1,
                    DecoratedBox(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), boxShadow: softShadow(.6)),
                      child: PhotoCard('summit', spot: _spot == null ? null : _spot! - Offset(w * .2, 0)),
                    ),
                  ),
                ),
              ),
              // second photo, framed
              Positioned(
                left: 0,
                bottom: 0,
                width: w * .44,
                height: h * .46,
                child: Reveal(
                  delay: const Duration(milliseconds: 750),
                  dy: 40,
                  child: _layer(
                    2.4,
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFF2B303A), width: 5),
                        boxShadow: softShadow(.6),
                      ),
                      child: const PhotoCard('mixer', radius: 19),
                    ),
                  ),
                ),
              ),
              // chips
              Positioned(
                right: -4,
                bottom: h * .08,
                child: Reveal(
                  delay: const Duration(milliseconds: 1000),
                  child: _layer(3.4, _bob(0, _chip(CountUp(10000, suffix: '+', group: true, style: serif(26, c: goldHi)), 'Active Investors & CXOs'))),
                ),
              ),
              Positioned(
                left: w * .04,
                top: h * .05,
                child: Reveal(
                  delay: const Duration(milliseconds: 1200),
                  child: _layer(1.8, _bob(.4, ConstrainedBox(constraints: const BoxConstraints(maxWidth: 190), child: _chip(Text('DAN Syndicate', style: serif(19, c: goldHi)), 'New Delhi, India · Active dealflow')))),
                ),
              ),
            ]),
          );
        }),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Generic touch tilt (3D) with elastic return, usable on any card.
// Uses a raw Listener so it never fights horizontal scrolling.
// ─────────────────────────────────────────────────────────────────────────────
class Tilt3D extends StatefulWidget {
  final Widget child;
  final double amount;
  const Tilt3D({super.key, required this.child, this.amount = .35});
  @override
  State<Tilt3D> createState() => _Tilt3DState();
}

class _Tilt3DState extends State<Tilt3D> {
  Offset _t = Offset.zero;
  bool _down = false;
  Offset? _spot;

  void _upd(PointerEvent e, Size s) => setState(() {
        _down = true;
        _spot = e.localPosition;
        _t = Offset((e.localPosition.dx / s.width - .5).clamp(-.5, .5).toDouble(), (e.localPosition.dy / s.height - .5).clamp(-.5, .5).toDouble());
      });

  void _end() => setState(() {
        _down = false;
        _spot = null;
        _t = Offset.zero;
      });

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: LayoutBuilder(builder: (_, box) {
          final s = Size(box.maxWidth.isFinite ? box.maxWidth : 200, box.maxHeight.isFinite ? box.maxHeight : 200);
          return Listener(
            onPointerDown: (e) => _upd(e, s),
            onPointerMove: (e) => _upd(e, s),
            onPointerUp: (_) => _end(),
            onPointerCancel: (_) => _end(),
            child: TweenAnimationBuilder<Offset>(
              tween: Tween<Offset>(begin: Offset.zero, end: _t),
              duration: Duration(milliseconds: _down ? 140 : 800),
              curve: _down ? Curves.easeOut : Curves.elasticOut,
              builder: (_, t, child) => Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .0013)
                  ..rotateX(-t.dy * widget.amount)
                  ..rotateY(t.dx * widget.amount),
                child: Stack(children: [
                  child!,
                  if (_spot != null)
                    Positioned.fill(
                      child: IgnorePointer(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: CustomPaint(painter: _SpotPainter(_spot!)))),
                    ),
                ]),
              ),
              child: widget.child,
            ),
          );
        }),
      );
}
