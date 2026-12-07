import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Oyun yalnızca dikey modda oynanır.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const BalonApp());
}

class BalonApp extends StatelessWidget {
  const BalonApp({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeData build(Brightness b) {
      final base = ThemeData(
        useMaterial3: true,
        brightness: b,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.coral, brightness: b),
      );
      return base.copyWith(textTheme: GoogleFonts.baloo2TextTheme(base.textTheme));
    }

    return MaterialApp(
      title: 'Balon Patlatmaca',
      debugShowCheckedModeBanner: false,
      theme: build(Brightness.light),
      darkTheme: build(Brightness.dark),
      home: const HomeScreen(),
    );
  }
}
