import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pati_discisi/data/levels_data.dart';
import 'package:pati_discisi/main.dart';
import 'package:pati_discisi/screens/clinic_game_screen.dart';
import 'package:pati_discisi/services/game_state.dart';
import 'package:pati_discisi/widgets/dental_tool_graphic.dart';

void main() {
  testWidgets(
      'Bekleme salonunda yan yana kediler görünür, kilitli kedi satın alma açar',
      (tester) async {
    final gameState = GameState();
    await tester.pumpWidget(
      PatiDiscisiApp(gameState: gameState, forceClassicHome: true),
    );
    await tester.pump();

    expect(find.text('PATİ DİŞÇİSİ'), findsOneWidget);
    expect(find.text('Tom'), findsOneWidget);
    expect(find.text('Garfield'), findsOneWidget);
    expect(find.text('Kar Topu'), findsOneWidget);

    // Kilitli Kar Topu'na dokununca satın alma / kilit açma penceresi açılır
    await tester.tap(find.text('Kar Topu'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('ÖZEL KEDİ HASTA'), findsOneWidget);

    // Pencereyi kapatıp mağazaya geç
    await tester.tap(find.text('Kapat'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byTooltip('MAĞAZA'));
    await tester.pumpAndSettle();
    expect(find.text('Dişçi Mağazası'), findsOneWidget);
  });

  testWidgets(
      'Klinik ekranı 3D tepsi, matkap ve yandan açılan dolgu kavanozları ile çalışır',
      (tester) async {
    final gameState = GameState();
    await tester.pumpWidget(
      MaterialApp(
        home: ClinicGameScreen(level: kLevels.first, gameState: gameState),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byTooltip('Cımbız'), findsOneWidget);
    expect(find.byTooltip('Diş Matkabı'), findsOneWidget);
    expect(find.byTooltip('Dolgu Malası'), findsOneWidget);

    await tester.tap(find.byTooltip('Dolgu Malası'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(FillingJarGraphic), findsWidgets);
  });
}
