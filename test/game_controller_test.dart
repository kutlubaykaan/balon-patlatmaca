import 'dart:ui';

import 'package:balon_patlatmaca/game/game_controller.dart';
import 'package:balon_patlatmaca/models/entities.dart';
import 'package:flutter_test/flutter_test.dart';

Balloon _balloon(BalloonType type, {double x = 100, double y = 300}) => Balloon(
      x: x, y: y, radius: 30, speed: 0, phase: 0, type: type, rgb: 0xFF5A5F);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameController g;
  setUp(() {
    g = GameController()
      ..resize(const Size(400, 800))
      ..start(GameMode.classic);
  });

  test('normal balona dokununca 1 puan', () {
    g.balloons.add(_balloon(BalloonType.normal));
    g.tap(const Offset(100, 300));
    expect(g.score, 1);
    expect(g.balloons, isEmpty);
  });

  test('altın balon 5 puan', () {
    g.balloons.add(_balloon(BalloonType.gold));
    g.tap(const Offset(100, 300));
    expect(g.score, 5);
  });

  test('boşluğa dokunmak bir şey yapmaz', () {
    g.balloons.add(_balloon(BalloonType.normal));
    g.tap(const Offset(350, 50));
    expect(g.score, 0);
    expect(g.balloons.length, 1);
  });

  test('klasik modda bomba can götürür, 3 bombada oyun biter', () {
    var ended = false;
    g.onGameOver = () => ended = true;
    for (var i = 0; i < 3; i++) {
      g.balloons.add(_balloon(BalloonType.bomb));
      g.tap(const Offset(100, 300));
    }
    expect(g.lives, 0);
    expect(ended, isTrue);
  });

  test('süreli modda bomba 5 saniye düşürür', () {
    g.start(GameMode.timed);
    g.balloons.add(_balloon(BalloonType.bomb));
    g.tap(const Offset(100, 300));
    expect(g.timeLeft, GameController.timedDuration - GameController.bombTimePenalty);
  });

  test('süre dolunca oyun biter', () {
    g.start(GameMode.timed);
    for (var i = 0; i < 1300; i++) {
      g.update(0.05);
    }
    expect(g.over, isTrue);
    expect(g.timeLeft, 0);
  });

  test('art arda patlatma kombo çarpanını artırır', () {
    for (var i = 0; i < 4; i++) {
      g.balloons.add(_balloon(BalloonType.normal));
      g.tap(const Offset(100, 300));
    }
    // 1 + 1 + 2 + 2 (3. patlatmadan sonra ×2)
    expect(g.multiplier, 2);
    expect(g.score, 6);
  });
}
