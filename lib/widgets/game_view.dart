import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../game/game_controller.dart';
import '../game/game_painter.dart';

/// Oyun döngüsünü (Ticker) çalıştırır, dokunmaları denetleyiciye iletir
/// ve sahneyi çizer.
class GameView extends StatefulWidget {
  const GameView({super.key, required this.controller});

  final GameController controller;

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration elapsed) {
    // Uzun takılmalarda balonların ışınlanmasını önlemek için üst sınır.
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = elapsed;
    widget.controller.update(dt);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return LayoutBuilder(builder: (context, box) {
      widget.controller.resize(box.biggest);
      return Listener(
        // Listener, GestureDetector'dan hızlıdır ve çoklu dokunmayı destekler.
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => widget.controller.tap(e.localPosition),
        child: RepaintBoundary(
          child: CustomPaint(
            size: box.biggest,
            painter: GamePainter(widget.controller, dark: dark),
          ),
        ),
      );
    });
  }
}
