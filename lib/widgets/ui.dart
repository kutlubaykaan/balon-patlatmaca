import 'package:flutter/material.dart';

import '../models/entities.dart';
import '../theme.dart';

/// Krem renkli, gölgeli oyun kartı.
class GameCard extends StatelessWidget {
  const GameCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: withAlpha(AppColors.ink, 0.22), offset: const Offset(0, 8)),
          BoxShadow(color: withAlpha(const Color(0xFF1B2350), 0.3), blurRadius: 50, offset: const Offset(0, 24)),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: AppColors.ink),
        textAlign: TextAlign.center,
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

/// Büyük, basılınca çöken mercan buton.
class BigButton extends StatefulWidget {
  const BigButton({super.key, required this.label, required this.onTap, this.color = AppColors.coral, this.shadow = AppColors.coralDark});

  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color shadow;

  @override
  State<BigButton> createState() => _BigButtonState();
}

class _BigButtonState extends State<BigButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final depth = _down ? 2.0 : 5.0;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) {
          setState(() => _down = false);
          widget.onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 60),
          margin: EdgeInsets.only(top: 8 + (5 - depth)),
          height: 56,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: widget.shadow, offset: Offset(0, depth))],
          ),
          child: Text(
            widget.label,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22),
          ),
        ),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  const GhostButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(foregroundColor: AppColors.ink),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
      ),
    );
  }
}

/// Üst bilgi şeridindeki yuvarlak etiket.
class Pill extends StatelessWidget {
  const Pill({super.key, this.label, required this.child});

  final String? label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: withAlpha(AppColors.card, 0.92),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [BoxShadow(color: withAlpha(AppColors.ink, 0.18), offset: const Offset(0, 3))],
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 20),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (label != null) ...[
            Text(label!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: withAlpha(AppColors.ink, 0.65))),
            const SizedBox(width: 6),
          ],
          child,
        ]),
      ),
    );
  }
}

/// Menüdeki açıklama için küçük balon çizimi.
class MiniBalloon extends StatelessWidget {
  const MiniBalloon({super.key, required this.type, this.size = 34});

  final BalloonType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size * 1.35), painter: _MiniBalloonPainter(type));
  }
}

class _MiniBalloonPainter extends CustomPainter {
  _MiniBalloonPainter(this.type);

  final BalloonType type;

  @override
  void paint(Canvas canvas, Size size) {
    final rgb = switch (type) {
      BalloonType.gold => AppColors.goldRgb,
      BalloonType.bomb => AppColors.bombRgb,
      BalloonType.normal => 0x4CC9F0,
    };
    final r = size.width * 0.42;
    final c = Offset(size.width / 2, r * 1.2);
    final body = Rect.fromCenter(center: c, width: r * 2, height: r * 2.36);
    canvas.drawOval(
      body,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          colors: [shade(rgb, 70), rgbColor(rgb), shade(rgb, -50)],
          stops: const [0, 0.55, 1],
        ).createShader(body),
    );
    if (type == BalloonType.bomb) {
      final p = Paint()
        ..color = AppColors.coral
        ..strokeWidth = r * 0.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(c + Offset(-r * .35, -r * .35), c + Offset(r * .35, r * .35), p);
      canvas.drawLine(c + Offset(r * .35, -r * .35), c + Offset(-r * .35, r * .35), p);
    }
    if (type == BalloonType.gold) {
      canvas.drawCircle(c, r * 0.28, Paint()..color = Colors.white);
    }
    canvas.drawLine(
      Offset(c.dx, c.dy + r * 1.18),
      Offset(c.dx, size.height),
      Paint()
        ..color = withAlpha(AppColors.ink, 0.5)
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniBalloonPainter old) => old.type != type;
}
