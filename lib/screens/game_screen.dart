import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../services/score_store.dart';
import '../theme.dart';
import '../widgets/game_view.dart';
import '../widgets/ui.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.mode});

  final GameMode mode;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  final _game = GameController();
  bool _showOver = false;
  bool _newRecord = false;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _game.onGameOver = _handleGameOver;
    _game.start(widget.mode);
  }

  Future<void> _handleGameOver() async {
    final record = await ScoreStore.submit(_game.mode, _game.score);
    final best = await ScoreStore.best(_game.mode);
    // Patlama efekti görünsün diye kısa bekleme.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _newRecord = record;
      _best = best;
      _showOver = true;
    });
  }

  void _restart() {
    setState(() => _showOver = false);
    _game.start(widget.mode);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Uygulama arka plana geçince oyunu duraklat.
    if (state != AppLifecycleState.resumed) _game.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        Positioned.fill(child: GameView(controller: _game)),
        ListenableBuilder(
          listenable: _game,
          builder: (context, _) => Stack(fit: StackFit.expand, children: [
            if (!_showOver) Positioned(top: 0, left: 0, right: 0, child: _Hud(game: _game)),
            if (!_showOver) Positioned(top: 0, left: 0, right: 0, child: _ComboBanner(game: _game)),
            if (_game.paused) _PauseOverlay(game: _game, onQuit: () => Navigator.of(context).pop()),
          ]),
        ),
        if (_showOver)
          _GameOverOverlay(
            game: _game,
            best: _best,
            newRecord: _newRecord,
            onAgain: _restart,
            onMenu: () => Navigator.of(context).pop(),
          ),
      ]),
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.game});

  final GameController game;

  @override
  Widget build(BuildContext context) {
    final timed = game.mode == GameMode.timed;
    final lowTime = timed && game.timeLeft <= 10;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
        child: Row(children: [
          Pill(label: 'Puan', child: Text('${game.score}')),
          const SizedBox(width: 8),
          Pill(label: 'Sv.', child: Text('${game.level}')),
          const Spacer(),
          if (timed)
            Pill(
              label: 'Süre',
              child: Text(
                game.timeLeft.ceil().toString(),
                style: TextStyle(color: lowTime ? AppColors.coral : AppColors.ink),
              ),
            )
          else
            Pill(
              child: Row(
                children: List.generate(
                  GameController.startLives,
                  (i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: Icon(
                      i < game.lives ? Icons.favorite : Icons.favorite_border,
                      size: 22,
                      color: i < game.lives ? AppColors.coral : withAlpha(AppColors.ink, 0.3),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 8),
          Material(
            color: withAlpha(AppColors.card, 0.92),
            shape: const CircleBorder(),
            elevation: 2,
            child: IconButton(
              tooltip: 'Duraklat',
              icon: const Icon(Icons.pause_rounded, color: AppColors.ink),
              onPressed: game.pause,
            ),
          ),
        ]),
      ),
    );
  }
}

class _ComboBanner extends StatelessWidget {
  const _ComboBanner({required this.game});

  final GameController game;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 64),
          child: AnimatedOpacity(
            opacity: game.showCombo ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: Text(
              'Kombo ×${game.multiplier}',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                shadows: [Shadow(color: withAlpha(AppColors.ink, 0.35), offset: const Offset(0, 3))],
              ),
            ),
          ),
          ),
        ),
      ),
    );
  }
}

class _Scrim extends StatelessWidget {
  const _Scrim({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: withAlpha(const Color(0xFF1B2350), 0.3),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: child),
          ),
        ),
      ),
    );
  }
}

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({required this.game, required this.onQuit});

  final GameController game;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    return _Scrim(
      child: GameCard(children: [
        const Text('Mola', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('Balonlar seni bekliyor.', style: TextStyle(color: withAlpha(AppColors.ink, 0.8))),
        const SizedBox(height: 8),
        BigButton(label: 'Devam et', onTap: game.resume),
        GhostButton(label: 'Ana menü', onTap: onQuit),
      ]),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({
    required this.game,
    required this.best,
    required this.newRecord,
    required this.onAgain,
    required this.onMenu,
  });

  final GameController game;
  final int best;
  final bool newRecord;
  final VoidCallback onAgain;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final title = game.mode == GameMode.timed ? 'Süre doldu!' : 'Oyun bitti!';
    return _Scrim(
      child: GameCard(children: [
        Text(title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _Stat(value: game.score, label: 'Puan'),
          const SizedBox(width: 24),
          _Stat(value: game.popped, label: 'Patlatılan'),
          const SizedBox(width: 24),
          _Stat(value: game.level, label: 'Seviye'),
        ]),
        const SizedBox(height: 12),
        newRecord
            ? const Text('Yeni rekor!',
                style: TextStyle(color: AppColors.coral, fontWeight: FontWeight.w800, fontSize: 18))
            : Text('En iyi: $best', style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 6),
        BigButton(label: 'Tekrar oyna', onTap: onAgain),
        GhostButton(label: 'Ana menü', onTap: onMenu),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text('$value', style: const TextStyle(fontSize: 34, height: 1, fontWeight: FontWeight.w800)),
      Text(label, style: TextStyle(fontSize: 13, color: withAlpha(AppColors.ink, 0.65))),
    ]);
  }
}
