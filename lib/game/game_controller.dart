import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/entities.dart';
import '../theme.dart';

enum GameMode { classic, timed }

/// Oyunun tüm mantığı: balon üretimi, hareket, dokunma, puan, can, süre.
/// Çizimle ilgilenmez; [GamePainter] bu sınıftaki durumu çizer.
class GameController extends ChangeNotifier {
  GameController({this.demo = false});

  /// Ana menünün arka planında süzülen, dokunulamayan balonlar için.
  final bool demo;

  static const startLives = 3;
  static const timedDuration = 60.0;
  static const bombTimePenalty = 5.0;
  static const popsPerLevel = 15;
  static const comboWindow = 0.9;

  final Random _rng = Random();

  Size size = Size.zero;
  GameMode mode = GameMode.classic;

  final List<Balloon> balloons = [];
  final List<Particle> particles = [];
  final List<FloatingText> texts = [];
  final List<Cloud> clouds = [];

  int score = 0;
  int popped = 0;
  int lives = startLives;
  int level = 1;
  int combo = 0;
  double comboTimer = 0;
  double timeLeft = timedDuration;
  double spawnTimer = 0;
  double t = 0;

  bool running = false;
  bool paused = false;
  bool over = false;

  /// Oyun bittiğinde bir kez çağrılır.
  VoidCallback? onGameOver;

  int get multiplier => min(1 + combo ~/ 3, 5);
  bool get showCombo => comboTimer > 0 && multiplier > 1;

  void start(GameMode m) {
    mode = m;
    balloons.clear();
    particles.clear();
    texts.clear();
    score = 0;
    popped = 0;
    lives = startLives;
    level = 1;
    combo = 0;
    comboTimer = 0;
    timeLeft = timedDuration;
    spawnTimer = 0.3;
    t = 0;
    running = true;
    paused = false;
    over = false;
    notifyListeners();
  }

  void startDemo() {
    running = true;
    spawnTimer = 0;
  }

  void pause() {
    if (running && !paused && !demo) {
      paused = true;
      notifyListeners();
    }
  }

  void resume() {
    if (paused) {
      paused = false;
      notifyListeners();
    }
  }

  void resize(Size s) {
    size = s;
    if (clouds.isEmpty) {
      for (var i = 0; i < 6; i++) {
        clouds.add(Cloud(
          x: _rng.nextDouble() * 1.2,
          y: 0.08 + i * 0.14 + _rng.nextDouble() * 0.05,
          scale: 0.6 + _rng.nextDouble() * 0.7,
          speed: 0.004 + _rng.nextDouble() * 0.006,
        ));
      }
    }
  }

  // ---------------------------------------------------------------- döngü

  void update(double dt) {
    if (size == Size.zero) return;

    for (final c in clouds) {
      c.x += c.speed * dt;
      if (c.x > 1.3) c.x = -0.3;
    }

    if (running && !paused) {
      t += dt;

      spawnTimer -= dt;
      if (spawnTimer <= 0) {
        _spawn();
        final base = demo ? 1.1 : max(0.28, 1.05 - level * 0.08);
        spawnTimer = base * (0.6 + _rng.nextDouble() * 0.6);
      }

      if (comboTimer > 0) {
        comboTimer -= dt;
        if (comboTimer <= 0) combo = 0;
      }

      if (!demo && mode == GameMode.timed) {
        timeLeft -= dt;
        if (timeLeft <= 0) {
          timeLeft = 0;
          _end();
        }
      }

      for (var i = balloons.length - 1; i >= 0 && running; i--) {
        final b = balloons[i];
        b.y -= b.speed * dt;
        if (b.y < -b.radius * 3) {
          balloons.removeAt(i);
          // Klasik modda kaçan normal balon bir can götürür.
          if (!demo && mode == GameMode.classic && b.type == BalloonType.normal) {
            lives--;
            combo = 0;
            HapticFeedback.mediumImpact();
            if (lives <= 0) _end();
          }
        }
      }
    }

    // Patlama efektleri oyun bitse de tamamlansın.
    for (var i = particles.length - 1; i >= 0; i--) {
      final p = particles[i];
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += 400 * dt;
      p.life -= dt;
      if (p.life <= 0) particles.removeAt(i);
    }
    for (var i = texts.length - 1; i >= 0; i--) {
      final tx = texts[i];
      tx.y -= 40 * dt;
      tx.life -= dt;
      if (tx.life <= 0) texts.removeAt(i);
    }

    notifyListeners();
  }

  void _spawn() {
    final r0 = max(22.0, min(size.width, 520.0) * 0.085);
    final roll = _rng.nextDouble();
    var type = BalloonType.normal;
    if (roll < min(0.06 + level * 0.01, 0.14)) {
      type = BalloonType.gold;
    } else if (!demo && level >= 2 && roll > 1 - min(0.05 + level * 0.015, 0.2)) {
      type = BalloonType.bomb;
    }

    final r = type == BalloonType.gold ? r0 * 0.8 : r0 * (0.9 + _rng.nextDouble() * 0.25);
    final speedScale = size.height / 800 + 0.25;
    var speed = (55 + level * 12 + _rng.nextDouble() * 30) * speedScale;
    if (type == BalloonType.gold) speed *= 1.5;
    if (demo) speed *= 0.6;

    final rgb = switch (type) {
      BalloonType.gold => AppColors.goldRgb,
      BalloonType.bomb => AppColors.bombRgb,
      BalloonType.normal =>
        AppColors.balloonPalette[_rng.nextInt(AppColors.balloonPalette.length)],
    };

    balloons.add(Balloon(
      x: r + _rng.nextDouble() * max(1.0, size.width - 2 * r),
      y: size.height + r * 1.6,
      radius: r,
      speed: speed,
      phase: _rng.nextDouble() * pi * 2,
      type: type,
      rgb: rgb,
    ));
  }

  // ------------------------------------------------------------- dokunma

  /// Dokunulan noktada balon varsa patlatır. En üstteki (en son çizilen) önceliklidir.
  void tap(Offset p) {
    if (!running || paused || demo) return;
    for (var i = balloons.length - 1; i >= 0; i--) {
      final b = balloons[i];
      final dx = (p.dx - b.x - b.sway(t)) / b.radius;
      final dy = (p.dy - b.y) / (b.radius * 1.18);
      // 1.35: parmakla oynarken affedici isabet alanı
      if (dx * dx + dy * dy < 1.35) {
        balloons.removeAt(i);
        _pop(b);
        return;
      }
    }
  }

  void _pop(Balloon b) {
    if (b.type == BalloonType.bomb) {
      combo = 0;
      comboTimer = 0;
      _burst(b, 26, 0xFF5A5F);
      HapticFeedback.heavyImpact();
      if (mode == GameMode.classic) {
        lives--;
        texts.add(FloatingText(x: b.x, y: b.y, text: '−1 can', rgb: 0xFF5A5F));
        if (lives <= 0) _end();
      } else {
        timeLeft = max(0.0, timeLeft - bombTimePenalty);
        texts.add(FloatingText(x: b.x, y: b.y, text: '−${bombTimePenalty.toInt()} sn', rgb: 0xFF5A5F));
        if (timeLeft <= 0) _end();
      }
      return;
    }

    combo = comboTimer > 0 ? combo + 1 : 1;
    comboTimer = comboWindow;
    final pts = (b.type == BalloonType.gold ? 5 : 1) * multiplier;
    score += pts;
    popped++;
    _burst(b, b.type == BalloonType.gold ? 22 : 14, b.rgb);
    HapticFeedback.selectionClick();
    texts.add(FloatingText(
      x: b.x,
      y: b.y,
      text: '+$pts',
      rgb: b.type == BalloonType.gold ? AppColors.goldRgb : 0xFFFFFF,
    ));

    final newLevel = 1 + popped ~/ popsPerLevel;
    if (newLevel > level) {
      level = newLevel;
      texts.add(FloatingText(
        x: size.width / 2,
        y: size.height / 2,
        text: 'Seviye $level!',
        rgb: 0xFFFFFF,
        big: true,
        life: 1.4,
      ));
    }
  }

  void _burst(Balloon b, int n, int rgb) {
    for (var i = 0; i < n; i++) {
      final a = _rng.nextDouble() * pi * 2;
      final v = 80 + _rng.nextDouble() * 220;
      particles.add(Particle(
        x: b.x,
        y: b.y,
        vx: cos(a) * v,
        vy: sin(a) * v,
        size: 3 + _rng.nextDouble() * 5,
        rgb: rgb,
      ));
    }
  }

  void _end() {
    if (over) return;
    running = false;
    over = true;
    combo = 0;
    comboTimer = 0;
    onGameOver?.call();
  }
}
