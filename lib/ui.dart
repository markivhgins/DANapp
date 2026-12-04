import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'fx.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DAN design tokens — mirrored from dan.css / dan-skin.css on the website
//   --ink #2B303A · --slate #383E4A · --gold #E5BE73 · --gold-hi #F4E58E
//   --gold-deep #8A6420 · --goldg 135deg #F6EC93 → #E9CD70 → #DDAA40
// ─────────────────────────────────────────────────────────────────────────────
const gold = Color(0xFFE5BE73);
const goldHi = Color(0xFFF4E58E);
const gold2 = Color(0xFFDDAA40);
const goldDeep = Color(0xFF8A6420);
const slate = Color(0xFF383E4A);
const slateHi = Color(0xFF3B4250);
const ink = Color(0xFF1D2129); // deepest background (end of the hero gradient)
const card = Color(0xFF272C36); // raised surface
const line = Color(0xFF3A4150); // hairline border
const muted = Color(0xFFC3C7D1); // --lt on dark
const dim = Color(0xFF8E95A5);

const goldGrad = LinearGradient(
  colors: [Color(0xFFF6EC93), Color(0xFFE9CD70), Color(0xFFDDAA40)],
  stops: [0, .45, 1],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const heroGrad = LinearGradient(
  colors: [slateHi, slate, ink],
  stops: [0, .45, 1],
  begin: Alignment(-.5, -1),
  end: Alignment(.5, 1),
);

const easeLux = Cubic(.2, .7, .1, 1); // website's cubic-bezier(.2,.7,.1,1)

List<BoxShadow> softShadow([double a = .35]) => [
      BoxShadow(color: Colors.black.withValues(alpha: a), blurRadius: 30, spreadRadius: -10, offset: const Offset(0, 18)),
    ];

TextStyle serif(double s, {Color c = Colors.white, FontStyle? st}) => GoogleFonts.fraunces(
      fontSize: s,
      color: c,
      height: 1.1,
      fontStyle: st,
      fontWeight: FontWeight.w400,
      letterSpacing: -s * .012,
    );

TextStyle sans(double s, {Color c = muted, FontWeight w = FontWeight.w400, double h = 1.5}) =>
    GoogleFonts.inter(fontSize: s, color: c, fontWeight: w, height: h);

ThemeData danTheme() {
  final base = ThemeData.dark();
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: ink,
    colorScheme: const ColorScheme.dark(primary: gold, secondary: gold2, surface: card),
    textTheme: GoogleFonts.interTextTheme(base.textTheme),
    useMaterial3: true,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: Colors.white,
      titleTextStyle: serif(20),
    ),
    dividerColor: line,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF222731),
      contentTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: gold, width: 1.2),
      ),
      elevation: 12,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 128),
    ),
  );
}

void danToast(BuildContext context, String message, {bool isSuccess = true}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 128),
        backgroundColor: const Color(0xFF222731),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: isSuccess ? gold : Colors.redAccent.withValues(alpha: 0.6), width: 1.2),
        ),
        content: Row(children: [
          Icon(isSuccess ? Icons.check_circle_outline : Icons.info_outline, color: isSuccess ? gold : Colors.redAccent, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500))),
        ]),
        duration: const Duration(seconds: 3),
      ),
    );
}

// ─────────────────────────────────────────────────────────────────────────────
// Radial backdrop — website `.hero` (radial gold glow over slate→ink)
// Hardware-accelerated static gradient (zero continuous CPU draw calls)
// ─────────────────────────────────────────────────────────────────────────────
class DanBackdrop extends StatelessWidget {
  const DanBackdrop({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: heroGrad),
          child: Stack(children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.75, -0.7),
                    radius: 0.95,
                    colors: [Color(0x14E5BE73), Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-0.85, 0.55),
                    radius: 0.8,
                    colors: [Color(0x0AE5BE73), Colors.transparent],
                  ),
                ),
              ),
            ),
          ]),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Reveal (fade + rise), like the website's scroll reveals
// ─────────────────────────────────────────────────────────────────────────────
class Reveal extends StatefulWidget {
  final Widget child;
  final int index; // stagger slot
  final Duration delay;
  final double dy;
  const Reveal({super.key, required this.child, this.index = 0, this.delay = Duration.zero, this.dy = 26});
  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: easeLux);
  bool _isDone = false;

  @override
  void initState() {
    super.initState();
    final d = widget.delay + Duration(milliseconds: 50 * math.min(widget.index, 6));
    Future.delayed(d, () {
      if (mounted) {
        _c.forward().then((_) {
          if (mounted) setState(() => _isDone = true);
        });
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDone) return widget.child;
    return AnimatedBuilder(
      animation: _a,
      child: widget.child,
      builder: (_, child) => Opacity(
        opacity: _a.value.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, (1 - _a.value) * widget.dy), child: child),
      ),
    );
  }
}

// Press feedback: scale down, spring back.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  const Pressable({super.key, required this.child, this.onTap, this.scale = .96});
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      );
}

// Gold gradient text with a travelling highlight.
class GoldText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final bool shimmer;
  const GoldText(this.text, {super.key, required this.style, this.shimmer = true});
  @override
  State<GoldText> createState() => _GoldTextState();
}

class _GoldTextState extends State<GoldText> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 4));

  @override
  void initState() {
    super.initState();
    if (widget.shimmer) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          final p = _c.value;
          return ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (r) => LinearGradient(
              colors: const [Color(0xFFDDAA40), Color(0xFFF6EC93), Color(0xFFE9CD70), Color(0xFFDDAA40)],
              stops: const [0, .35, .6, 1],
              begin: Alignment(-2 + 4 * p, -.3),
              end: Alignment(-1 + 4 * p, .3),
              tileMode: TileMode.mirror,
            ).createShader(r),
            child: Text(widget.text, style: widget.style.copyWith(color: Colors.white)),
          );
        },
      );
}

// Number that counts up on first build.
class CountUp extends StatelessWidget {
  final double to;
  final String prefix, suffix;
  final int decimals;
  final TextStyle style;
  final bool group;
  const CountUp(this.to, {super.key, this.prefix = '', this.suffix = '', this.decimals = 0, required this.style, this.group = false});

  String _fmt(double v) {
    var s = v.toStringAsFixed(decimals);
    if (group) {
      final parts = s.split('.');
      final r = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
      s = parts.length > 1 ? '$r.${parts[1]}' : r;
    }
    return s;
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: to),
        duration: const Duration(milliseconds: 1600),
        curve: easeLux,
        builder: (_, v, __) => Text('$prefix${_fmt(v)}$suffix', style: style),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Buttons
// ─────────────────────────────────────────────────────────────────────────────
class GoldButton extends StatefulWidget {
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  const GoldButton(this.text, {super.key, this.onTap, this.icon});
  @override
  State<GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<GoldButton> with SingleTickerProviderStateMixin {
  late final AnimationController _sheen = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat();

  @override
  void dispose() {
    _sheen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Pressable(
        onTap: widget.onTap,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: goldGrad,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: goldDeep.withValues(alpha: .35)),
            boxShadow: [BoxShadow(color: const Color(0xFFB8893A).withValues(alpha: .55), blurRadius: 26, spreadRadius: -10, offset: const Offset(0, 12))],
          ),
          child: Stack(alignment: Alignment.center, children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _sheen,
                builder: (_, __) => FractionallySizedBox(
                  widthFactor: .3,
                  alignment: Alignment(-1.8 + 4.0 * _sheen.value, 0),
                  child: Transform(
                    transform: Matrix4.skewX(-.4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: .38), Colors.white.withValues(alpha: 0)]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
              if (widget.icon != null) ...[Icon(widget.icon, color: slate, size: 18), const SizedBox(width: 8)],
              Flexible(
                child: Text(
                  widget.text,
                  style: GoogleFonts.inter(color: slate, fontWeight: FontWeight.w700, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ]),
          ]),
        ),
      );
}

class GhostButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  const GhostButton(this.text, {super.key, this.onTap, this.icon});
  @override
  Widget build(BuildContext c) => Pressable(
        onTap: onTap,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: .6)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, color: goldHi, size: 18), const SizedBox(width: 8)],
            Flexible(
              child: Text(
                text,
                style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ]),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Cards — 20px radius, hairline border, soft shadow, touch-follow gold glow
// ─────────────────────────────────────────────────────────────────────────────
class Panel extends StatefulWidget {
  final Widget child;
  final EdgeInsets pad;
  final bool glow;
  final VoidCallback? onTap;
  const Panel({super.key, required this.child, this.pad = const EdgeInsets.all(20), this.glow = false, this.onTap});
  @override
  State<Panel> createState() => _PanelState();
}

class _PanelState extends State<Panel> {
  Offset? _p;

  @override
  Widget build(BuildContext c) {
    final body = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: easeLux,
      padding: widget.pad,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: widget.glow
            ? LinearGradient(colors: [gold.withValues(alpha: .16), card, card], begin: Alignment.topRight, end: Alignment.bottomLeft, stops: const [0, .55, 1])
            : const LinearGradient(colors: [Color(0xFF2B303A), Color(0xFF252A33)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: widget.glow ? gold.withValues(alpha: .55) : (_p != null ? gold.withValues(alpha: .4) : line)),
        boxShadow: [
          ...softShadow(),
          if (widget.glow) BoxShadow(color: gold.withValues(alpha: .12), blurRadius: 30, spreadRadius: -4),
        ],
      ),
      child: widget.child,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Listener(
        onPointerDown: (e) => setState(() => _p = e.localPosition),
        onPointerUp: (_) => setState(() => _p = null),
        onPointerCancel: (_) => setState(() => _p = null),
        child: Stack(children: [
          widget.onTap == null ? body : Pressable(onTap: widget.onTap, scale: .985, child: body),
          if (_p != null)
            Positioned.fill(
              child: IgnorePointer(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: CustomPaint(painter: _GlowPainter(_p!)),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  final Offset p;
  _GlowPainter(this.p);
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromCircle(center: p, radius: 150);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = RadialGradient(colors: [gold.withValues(alpha: .20), Colors.transparent]).createShader(r),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter o) => o.p != p;
}

class Tag extends StatelessWidget {
  final String t;
  const Tag(this.t, {super.key});
  @override
  Widget build(BuildContext c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: gold.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: gold.withValues(alpha: .28)),
        ),
        child: Text(t, style: GoogleFonts.inter(color: goldHi, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: .3)),
      );
}

// Pulsing live dot.
class PulseDot extends StatefulWidget {
  const PulseDot({super.key});
  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: SizedBox(
          width: 16,
          height: 16,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => Stack(alignment: Alignment.center, children: [
              Container(
                width: 6 + 10 * _c.value,
                height: 6 + 10 * _c.value,
                decoration: BoxDecoration(shape: BoxShape.circle, color: gold.withValues(alpha: .45 * (1 - _c.value))),
              ),
              Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: gold)),
            ]),
          ),
        ),
      );
}

class Head extends StatelessWidget {
  final String eyebrow, title;
  const Head(this.eyebrow, this.title, {super.key});
  @override
  Widget build(BuildContext c) => Padding(
        padding: const EdgeInsets.only(top: 34, bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: easeLux,
              builder: (_, v, __) => Container(width: 26 * v, height: 1.5, decoration: const BoxDecoration(gradient: goldGrad)),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(eyebrow.toUpperCase(), style: GoogleFonts.inter(color: gold, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 10),
          Text(title, style: serif(28)),
        ]),
      );
}

// Inner-page banner (website `.phero`).
class PageHero extends StatelessWidget {
  final String eyebrow, title, sub;
  const PageHero(this.eyebrow, this.title, {super.key, this.sub = ''});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: gold.withValues(alpha: .18)),
          gradient: const RadialGradient(center: Alignment(.9, -.9), radius: 1.3, colors: [Color(0x10E5BE73), Color(0xFF232832)], stops: [0, .8]),
          boxShadow: softShadow(.45),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          const Positioned(right: -110, top: -40, width: 300, height: 300, child: GuillocheRose(opacity: .06)),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [const PulseDot(), const SizedBox(width: 6), Flexible(child: Tag(eyebrow))]),
              const SizedBox(height: 16),
              Text(title, style: serif(32)),
              if (sub.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(sub, style: sans(14, h: 1.6)),
              ],
            ]),
          ),
        ]),
      );
}

// Gold-ringed icon medallion.
class GoldIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  const GoldIcon(this.icon, {super.key, this.size = 40});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: gold.withValues(alpha: .12),
          border: Border.all(color: gold.withValues(alpha: .4)),
        ),
        child: Icon(icon, color: goldHi, size: size * .48),
      );
}

PreferredSizeWidget danAppBar(String title) => AppBar(
      title: Text(title, style: serif(20)),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            decoration: BoxDecoration(
              color: ink.withValues(alpha: .55),
              border: Border(bottom: BorderSide(color: gold.withValues(alpha: .18))),
            ),
          ),
        ),
      ),
    );

// Every screen is drawn over the luxury radial backdrop with silky scroll physics.
Widget page(List<Widget> kids) => Stack(children: [
      const Positioned.fill(child: DanBackdrop()),
      SafeArea(
        bottom: false,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 130),
          children: kids,
        ),
      ),
    ]);
