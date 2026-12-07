import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/entities.dart';
import '../theme.dart';
import 'game_controller.dart';

/// Gökyüzünü, bulutları, balonları ve patlama efektlerini çizer.
class GamePainter extends CustomPainter {
  GamePainter(this.c, {required this.dark}) : super(repaint: c);

  final GameController c;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    _sky(canvas, size);
    _clouds(canvas, size);
    for (final b in c.balloons) {
      _balloon(canvas, b);
    }
    _particles(canvas);
    _texts(canvas);
  }

  void _sky(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: dark
            ? const [AppColors.skyTopNight, AppColors.skyBottomNight]
            : const [AppColors.skyTopDay, AppColors.skyBottomDay],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  void _clouds(Canvas canvas, Size size) {
    final paint = Paint()..color = withAlpha(Colors.white, dark ? 0.18 : 0.7);
    for (final cl in c.clouds) {
      final x = cl.x * size.width;
      final y = cl.y * size.height;
      final s = cl.scale * min(size.width, 600) * 0.12;
      final path = Path()
        ..addOval(Rect.fromCircle(center: Offset(x, y), radius: s))
        ..addOval(Rect.fromCircle(center: Offset(x + s * 1.1, y - s * 0.35), radius: s * 1.15))
        ..addOval(Rect.fromCircle(center: Offset(x + s * 2.2, y), radius: s * 0.9))
        ..addRect(Rect.fromLTWH(x, y, s * 2.2, s * 0.9));
      canvas.drawPath(path, paint);
    }
  }

  void _balloon(Canvas canvas, Balloon b) {
    final sw = b.sway(c.t);
    final x = b.x + sw;
    final y = b.y;
    final r = b.radius;

    // İp
    final string = Path()
      ..moveTo(x, y + r * 1.18)
      ..cubicTo(x - sw * 2, y + r * 1.7, x + sw * 2, y + r * 2.2, x - sw, y + r * 2.7);
    canvas.drawPath(
      string,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = withAlpha(dark ? Colors.white : AppColors.ink, 0.55),
    );

    // Düğüm
    final knot = Path()
      ..moveTo(x, y + r * 1.1)
      ..lineTo(x - r * 0.13, y + r * 1.26)
      ..lineTo(x + r * 0.13, y + r * 1.26)
      ..close();
    canvas.drawPath(knot, Paint()..color = shade(b.rgb, -30));

    // Gövde
    final body = Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r * 2.36);
    canvas.drawOval(
      body,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 0.95,
          colors: [shade(b.rgb, 70), rgbColor(b.rgb), shade(b.rgb, -50)],
          stops: const [0, 0.55, 1],
        ).createShader(body),
    );

    // Parlama
    canvas.save();
    canvas.translate(x - r * 0.42, y - r * 0.45);
    canvas.rotate(-0.5);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 0.32, height: r * 0.6),
      Paint()..color = withAlpha(Colors.white, 0.5),
    );
    canvas.restore();

    if (b.type == BalloonType.bomb) {
      final p = Paint()
        ..color = AppColors.coral
        ..strokeWidth = r * 0.16
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(x - r * .35, y - r * .35), Offset(x + r * .35, y + r * .35), p);
      canvas.drawLine(Offset(x + r * .35, y - r * .35), Offset(x - r * .35, y + r * .35), p);
    } else if (b.type == BalloonType.gold) {
      canvas.drawPath(_star(Offset(x, y + r * 0.05), r * 0.42), Paint()..color = Colors.white);
    }
  }

  Path _star(Offset c, double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -pi / 2 + i * pi / 5;
      final rr = i.isOdd ? radius * 0.45 : radius;
      final pt = Offset(c.dx + cos(a) * rr, c.dy + sin(a) * rr);
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    return path..close();
  }

  void _particles(Canvas canvas) {
    for (final p in c.particles) {
      final o = (p.life / Particle.maxLife).clamp(0.0, 1.0);
      canvas.drawCircle(Offset(p.x, p.y), p.size, Paint()..color = withAlpha(rgbColor(p.rgb), o));
    }
  }

  void _texts(Canvas canvas) {
    for (final t in c.texts) {
      final o = t.life.clamp(0.0, 1.0);
      final fontSize = t.big ? 44.0 : 26.0;
      final style = GoogleFonts.baloo2(fontSize: fontSize, fontWeight: FontWeight.w800);

      final stroke = TextPainter(
        text: TextSpan(
          text: t.text,
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5
              ..color = withAlpha(AppColors.ink, 0.45 * o),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final fill = TextPainter(
        text: TextSpan(text: t.text, style: style.copyWith(color: withAlpha(rgbColor(t.rgb), o))),
        textDirection: TextDirection.ltr,
      )..layout();

      final pos = Offset(t.x - fill.width / 2, t.y - fill.height / 2);
      stroke.paint(canvas, pos);
      fill.paint(canvas, pos);
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter old) => old.c != c || old.dark != dark;
}
