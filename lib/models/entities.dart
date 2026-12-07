import 'dart:math' as math;

enum BalloonType { normal, gold, bomb }

class Balloon {
  Balloon({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.phase,
    required this.type,
    required this.rgb,
  });

  double x;
  double y;
  final double radius;
  final double speed; // piksel / saniye (yukarı doğru)
  final double phase; // sallanma fazı
  final BalloonType type;
  final int rgb;

  /// Balonun rüzgârda yatay sallanma miktarı.
  double sway(double t) => math.sin(t * 2 + phase) * radius * 0.12;
}

class Particle {
  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.rgb,
    this.life = maxLife,
  });

  static const maxLife = 0.6;

  double x, y, vx, vy, life;
  final double size;
  final int rgb;
}

class FloatingText {
  FloatingText({
    required this.x,
    required this.y,
    required this.text,
    required this.rgb,
    this.big = false,
    this.life = 1.0,
  });

  final double x;
  double y;
  double life;
  final String text;
  final int rgb;
  final bool big;
}

class Cloud {
  Cloud({required this.x, required this.y, required this.scale, required this.speed});

  double x; // ekran genişliğine oranla
  final double y; // ekran yüksekliğine oranla
  final double scale;
  final double speed;
}
