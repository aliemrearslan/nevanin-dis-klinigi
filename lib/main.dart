import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/cats_data.dart';
import 'data/levels_data.dart';
import 'screens/home_screen.dart';
import 'screens/simulator_3d_screen.dart';
import 'services/game_state.dart';
import 'services/sound_service.dart';
import 'theme/app_theme.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  await SoundService.instance.init();
  final gameState = GameState();
  await gameState.load();

  const envCat = String.fromEnvironment('QA_CAT');
  const envTool = String.fromEnvironment('QA_TOOL');
  final qaCatId = envCat.isNotEmpty ? envCat : null;
  final qaToolId = envTool.isNotEmpty ? envTool : null;

  runApp(PatiDiscisiApp(
    gameState: gameState,
    initialCatId: qaCatId,
    initialToolId: qaToolId,
  ));
}

class PatiDiscisiApp extends StatelessWidget {
  final GameState gameState;
  final bool forceClassicHome;
  final String? initialCatId;
  final String? initialToolId;

  const PatiDiscisiApp({
    super.key,
    required this.gameState,
    this.forceClassicHome = false,
    this.initialCatId,
    this.initialToolId,
  });

  @override
  Widget build(BuildContext context) {
    final use3DSimulator = !kIsWeb && !forceClassicHome;
    return MaterialApp(
      title: "Neva'nın Diş Kliniği",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(),
      home: use3DSimulator
          ? Simulator3DScreen(
              gameState: gameState,
              initialLevel: initialCatId != null ? kLevels.first : null,
              initialCat: initialCatId != null ? getCatById(initialCatId!) : null,
              initialToolId: initialToolId,
            )
          : HomeScreen(gameState: gameState),
    );
  }
}
