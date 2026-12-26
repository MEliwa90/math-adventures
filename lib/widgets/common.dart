import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key, required this.child, this.hills = true});

  final Widget child;
  final bool hills;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Palette.skyTop, Palette.skyMid, Color(0xFFF3FBEC)],
              stops: <double>[0.0, 0.55, 1.0],
            ),
          ),
        ),
        Positioned(top: 30, left: -50, child: _Cloud(size: 210)),
        Positioned(top: 150, right: -40, child: _Cloud(size: 150)),
        Positioned(top: 300, left: -30, child: _Cloud(size: 120)),
        if (hills)
          Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: HillsPainter())),
          ),
        child,
      ],
    );
  }
}

class _Cloud extends StatelessWidget {
  const _Cloud({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 0.55,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        borderRadius: BorderRadius.all(Radius.circular(size * 0.3)),
      ),
    );
  }
}

class HillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final back = Paint()..color = Palette.grass.withValues(alpha: 0.55);
    final front = Paint()..color = Palette.grass;
    final deep = Paint()..color = Palette.grassDark;

    final backPath = Path()
      ..moveTo(0, size.height * 0.86)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.74, size.width * 0.55, size.height * 0.86)
      ..quadraticBezierTo(size.width * 0.8, size.height * 0.95, size.width, size.height * 0.85)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backPath, back);

    final frontPath = Path()
      ..moveTo(0, size.height * 0.94)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.86, size.width * 0.7, size.height * 0.95)
      ..quadraticBezierTo(size.width * 0.88, size.height * 0.99, size.width, size.height * 0.94)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontPath, front);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.985)
        ..lineTo(size.width, size.height * 0.985)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      deep,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WoodenSign extends StatelessWidget {
  const WoodenSign({
    super.key,
    required this.text,
    this.fontSize = 26,
    this.padding = const EdgeInsets.symmetric(horizontal: 26, vertical: 10),
  });

  final String text;
  final double fontSize;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Palette.woodLight, Palette.wood, Palette.woodDark],
        ),
        border: Border.all(color: const Color(0xFFEBD3B0), width: 2.5),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: CustomPaint(painter: PlankPainter()),
            ),
          ),
          Padding(
            padding: padding,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: ts(size: fontSize, weight: FontWeight.w900, color: Colors.white).copyWith(
                shadows: <Shadow>[
                  Shadow(color: Colors.black.withValues(alpha: 0.35), offset: const Offset(0, 2), blurRadius: 3),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PlankPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    for (var y = 12.0; y < size.height; y += 14) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    final grid = Paint()
      ..color = Colors.black.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    for (var x = 18.0; x < size.width; x += 22) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GlossyButton extends StatelessWidget {
  const GlossyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = Palette.sky,
    this.deep = Palette.skyDeep,
    this.icon,
    this.height = 62,
    this.fontSize = 22,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color deep;
  final String? icon;
  final double height;
  final double fontSize;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final child = Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Container(
        height: height,
        width: expand ? double.infinity : null,
        padding: expand ? null : const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color.lerp(color, Colors.white, 0.28) ?? color,
              color,
              deep,
            ],
            stops: const <double>[0.0, 0.55, 1.0],
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(color: deep.withValues(alpha: 0.45), blurRadius: 12, offset: const Offset(0, 6)),
          ],
        ),
        child: Stack(
          children: <Widget>[
            Positioned(
              top: 6,
              left: 20,
              right: 20,
              child: Container(
                height: height * 0.26,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(height),
                  color: Colors.white.withValues(alpha: 0.28),
                ),
              ),
            ),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Text(icon!, style: TextStyle(fontSize: fontSize * 0.9)),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(size: fontSize, weight: FontWeight.w900, color: Colors.white).copyWith(
                        shadows: <Shadow>[
                          Shadow(color: Colors.black.withValues(alpha: 0.22), offset: const Offset(0, 2), blurRadius: 2),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return GestureDetector(
      onTap: onPressed,
      child: MouseRegion(cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer, child: child),
    );
  }
}

class CreamCard extends StatelessWidget {
  const CreamCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Palette.cream,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Palette.creamDeep, width: 1.5),
        boxShadow: <BoxShadow>[
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 5)),
        ],
      ),
      child: child,
    );
  }
}

class StarPill extends StatelessWidget {
  const StarPill({super.key, required this.stars});
  final int stars;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFFFFDB5A), Palette.yellow, Palette.yellowDeep],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9A200), width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(color: Palette.yellowDeep.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text('$stars', style: ts(size: 20, weight: FontWeight.w900, color: const Color(0xFF7A4A00))),
          const SizedBox(width: 6),
          const Text('⭐', style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }
}

class OwlImage extends StatelessWidget {
  const OwlImage({super.key, required this.asset, required this.size});
  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stack) => Icon(Icons.pets, size: size * 0.5, color: Palette.wood),
      ),
    );
  }
}

class DashedRRectPainter extends CustomPainter {
  const DashedRRectPainter({required this.color, this.radius = 12, this.dash = 6, this.gap = 5, this.stroke = 2.5});
  final Color color;
  final double radius;
  final double dash;
  final double gap;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke),
        Radius.circular(radius),
      ));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class TenFrame extends StatelessWidget {
  const TenFrame({
    super.key,
    required this.filled,
    this.total = 10,
    this.cell = 46,
    this.animate = false,
  });

  final int filled;
  final int total;
  final double cell;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final shown = filled.clamp(0, total);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate((total / 5).ceil(), (row) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List<Widget>.generate(5, (col) {
              final index = row * 5 + col;
              if (index >= total) return const SizedBox.shrink();
              final on = index < shown;
              return Padding(
                padding: const EdgeInsets.all(4),
                child: AnimatedScale(
                  duration: Duration(milliseconds: animate ? 260 : 0),
                  scale: on ? 1 : 0.96,
                  child: _FrameCell(size: cell, on: on),
                ),
              );
            }),
          );
        }),
      ),
    );
  }
}

class _FrameCell extends StatelessWidget {
  const _FrameCell({required this.size, required this.on});
  final double size;
  final bool on;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: on ? Palette.cream : Palette.cream.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (!on)
            Positioned.fill(
              child: CustomPaint(
                painter: const DashedRRectPainter(color: Color(0xFFE7C9A0), radius: 12),
              ),
            ),
          if (on)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Palette.yellowDeep, width: 2.5),
                ),
              ),
            ),
          if (on)
            Container(
              width: size * 0.62,
              height: size * 0.62,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment(-0.35, -0.45),
                  radius: 0.9,
                  colors: <Color>[Color(0xFFFF8A6B), Palette.tomato, Color(0xFFC93A1F)],
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class NumberBond extends StatelessWidget {
  const NumberBond({
    super.key,
    required this.total,
    required this.known,
    this.revealUnknown = false,
    this.width = 300,
  });

  final int total;
  final int known;
  final bool revealUnknown;
  final double width;

  @override
  Widget build(BuildContext context) {
    final unknown = total - known;
    final size = width * 0.3;
    return SizedBox(
      width: width,
      height: width * 0.62,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(painter: _BondLinesPainter(color: const Color(0xFFBFD3E2))),
          ),
          Positioned(
            top: 0,
            left: width / 2 - size / 2,
            child: _BondCircle(text: '$total', size: size, color: Palette.sky, deep: Palette.skyDeep),
          ),
          Positioned(
            bottom: 0,
            left: width * 0.08,
            child: _BondCircle(
              text: revealUnknown ? '$unknown' : '؟',
              size: size,
              color: revealUnknown ? Palette.yellow : Colors.transparent,
              deep: Palette.yellowDeep,
              dashed: !revealUnknown,
            ),
          ),
          Positioned(
            bottom: 0,
            right: width * 0.08,
            child: _BondCircle(text: '$known', size: size, color: Palette.yellow, deep: Palette.yellowDeep),
          ),
        ],
      ),
    );
  }
}

class _BondCircle extends StatelessWidget {
  const _BondCircle({
    required this.text,
    required this.size,
    required this.color,
    required this.deep,
    this.dashed = false,
  });

  final String text;
  final double size;
  final Color color;
  final Color deep;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final isSolid = !dashed;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSolid ? null : Colors.white.withValues(alpha: 0.6),
        gradient: isSolid
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color.lerp(color, Colors.white, 0.25) ?? color, color, deep],
              )
            : null,
        boxShadow: isSolid
            ? <BoxShadow>[BoxShadow(color: deep.withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 4))]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (dashed)
            Positioned.fill(
              child: CustomPaint(painter: const DashedRRectPainter(color: Color(0xFFB9C9D6), radius: 100, dash: 7, gap: 6, stroke: 3)),
            ),
          Text(
            text,
            style: ts(
              size: size * 0.36,
              weight: FontWeight.w900,
              color: isSolid ? Colors.white : Palette.grey,
            ),
          ),
        ],
      ),
    );
  }
}

class _BondLinesPainter extends CustomPainter {
  const _BondLinesPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final top = Offset(size.width / 2, size.height * 0.3);
    canvas.drawLine(top, Offset(size.width * 0.22, size.height * 0.68), paint);
    canvas.drawLine(top, Offset(size.width * 0.78, size.height * 0.68), paint);
  }

  @override
  bool shouldRepaint(covariant _BondLinesPainter oldDelegate) => oldDelegate.color != color;
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.earned, this.size = 56, this.total = 3});
  final int earned;
  final double size;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(total, (i) {
        final on = i < earned;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: size * 0.08),
          child: Icon(
            Icons.star_rounded,
            size: size,
            color: on ? Palette.yellow : Palette.greyLight,
            shadows: <Shadow>[
              if (on) Shadow(color: Palette.yellowDeep.withValues(alpha: 0.6), blurRadius: 8, offset: const Offset(0, 3)),
            ],
          ),
        );
      }),
    );
  }
}

class Confetti extends StatefulWidget {
  const Confetti({super.key, this.pieces = 34});
  final int pieces;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _ConfettiPainter(progress: _controller.value, pieces: widget.pieces),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress, required this.pieces});
  final double progress;
  final int pieces;

  static const _colors = <Color>[
    Palette.yellow,
    Palette.coral,
    Palette.mint,
    Palette.sky,
    Color(0xFFB98CF0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    for (var i = 0; i < pieces; i++) {
      final startX = random.nextDouble() * size.width;
      final speed = 0.4 + random.nextDouble() * 0.8;
      final drift = (random.nextDouble() - 0.5) * 60;
      final rotation = random.nextDouble() * math.pi * 2;
      final t = (progress * speed + random.nextDouble()) % 1.0;
      final y = t * size.height * 1.1 - 20;
      final x = startX + drift * t;
      final paint = Paint()..color = _colors[i % _colors.length].withValues(alpha: 0.85);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation + t * 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -7, 8, 14), const Radius.circular(2)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => oldDelegate.progress != progress;
}

class ProgressDots extends StatelessWidget {
  const ProgressDots({super.key, required this.count, required this.current});
  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(count, (i) {
        final active = i <= current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 26 : 12,
          height: 12,
          decoration: BoxDecoration(
            color: active ? Palette.sky : Palette.greyLight,
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({super.key, required this.icon, required this.onPressed, this.size = 44, this.background = Palette.cream});
  final IconData icon;
  final VoidCallback onPressed;
  final double size;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          boxShadow: <BoxShadow>[
            BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 6, offset: const Offset(0, 3)),
          ],
        ),
        child: Icon(icon, size: size * 0.5, color: Palette.navy),
      ),
    );
  }
}

IconData backIconFor(BuildContext context) {
  final rtl = Directionality.of(context) == TextDirection.rtl;
  return rtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded;
}
