import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../models/entities.dart';
import '../services/score_store.dart';
import '../theme.dart';
import '../widgets/game_view.dart';
import '../widgets/ui.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Arka planda süzülen dekor balonları.
  final _demo = GameController(demo: true)..startDemo();
  int _bestClassic = 0;
  int _bestTimed = 0;

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final c = await ScoreStore.best(GameMode.classic);
    final t = await ScoreStore.best(GameMode.timed);
    if (mounted) setState(() {
      _bestClassic = c;
      _bestTimed = t;
    });
  }

  Future<void> _play(GameMode mode) async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => GameScreen(mode: mode),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
    _loadBest();
  }

  @override
  void dispose() {
    _demo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        Positioned.fill(child: GameView(controller: _demo)),
        Positioned.fill(child: ColoredBox(color: withAlpha(const Color(0xFF1B2350), 0.18))),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: GameCard(children: [
                const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  MiniBalloon(type: BalloonType.normal, size: 44),
                  SizedBox(width: 6),
                  MiniBalloon(type: BalloonType.gold, size: 40),
                ]),
                const SizedBox(height: 6),
                const Text('Balon Patlatmaca',
                    style: TextStyle(fontSize: 40, height: 1.02, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  'Balonlar kaçmadan dokun, patlat! Arka arkaya patlattıkça çarpan büyür.',
                  style: TextStyle(fontSize: 16, color: withAlpha(AppColors.ink, 0.8)),
                ),
                const SizedBox(height: 14),
                const Row(children: [
                  _Legend(type: BalloonType.normal, title: 'Normal', value: '+1'),
                  SizedBox(width: 8),
                  _Legend(type: BalloonType.gold, title: 'Altın', value: '+5'),
                  SizedBox(width: 8),
                  _Legend(type: BalloonType.bomb, title: 'Bomba', value: 'Dokunma!'),
                ]),
                const SizedBox(height: 10),
                BigButton(label: 'Klasik', onTap: () => _play(GameMode.classic)),
                const _ModeHint('3 can · kaçan balon can götürür'),
                BigButton(
                  label: 'Süreli · 60 sn',
                  color: const Color(0xFF3A86FF),
                  shadow: const Color(0xFF225FC2),
                  onTap: () => _play(GameMode.timed),
                ),
                const _ModeHint('Süre dolana kadar patlat · bomba −5 sn'),
                const SizedBox(height: 6),
                Text('En iyi — Klasik: $_bestClassic   Süreli: $_bestTimed',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.type, required this.title, required this.value});

  final BalloonType type;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Column(children: [
          MiniBalloon(type: type, size: 28),
          const SizedBox(height: 2),
          Text(title, style: const TextStyle(fontSize: 13, height: 1.2)),
          Text(value, style: const TextStyle(fontSize: 13, height: 1.2, fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }
}

class _ModeHint extends StatelessWidget {
  const _ModeHint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Text(text, style: TextStyle(fontSize: 13, color: withAlpha(AppColors.ink, 0.65))),
    );
  }
}
