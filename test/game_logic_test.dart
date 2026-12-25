import 'package:flutter_test/flutter_test.dart';
import 'package:pati_discisi/data/cats_data.dart';
import 'package:pati_discisi/data/levels_data.dart';
import 'package:pati_discisi/data/shop_catalog.dart';
import 'package:pati_discisi/screens/clinic_game_screen.dart';
import 'package:pati_discisi/services/game_state.dart';
import 'package:pati_discisi/services/store_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Pati Dişçisi Oyun Mantığı Testleri', () {
    test('10 level zorluk artışı ve doğru diş sayıları', () {
      expect(kLevels.length, 10);
      expect(kLevels.first.totalTeeth, 12);
      expect(kLevels.last.totalTeeth, 16);
      expect(kLevels[0].enableXray, false);
      expect(kLevels[2].enableXray, true);
      expect(kLevels[9].plaqueToughness > kLevels[0].plaqueToughness, true);
    });

    test('buildTeethForLevel sıralı diş teli numaralarını 1..N doğru atar', () {
      for (final level in kLevels) {
        final teeth = buildTeethForLevel(level);
        expect(teeth.length, level.totalTeeth);

        final bracketOrders = teeth
            .where((t) => t.needsBracket)
            .map((t) => t.bracketOrder)
            .toList()
          ..sort();
        expect(bracketOrders.length, level.bracketCount);
        for (int i = 0; i < bracketOrders.length; i++) {
          expect(bracketOrders[i], i + 1);
        }
      }
    });

    test('Başlangıçta 2 kedi ücretsiz açık, diğer 4 kedi satın alınarak açılır', () async {
      final state = GameState();
      expect(state.isCatUnlocked(getCatById('cat_pamuk')), true);
      expect(state.isCatUnlocked(getCatById('cat_boncuk')), true);
      expect(state.isCatUnlocked(getCatById('cat_kartopu')), false);
      expect(state.isCatUnlocked(getCatById('cat_moka')), false);
      expect(state.isCatUnlocked(getCatById('cat_prenses')), false);
      expect(state.isCatUnlocked(getCatById('cat_kral')), false);

      await state.completeLevel(
        levelNumber: 1,
        starsEarned: 3,
        coinsEarned: 200,
        gemsEarned: 5,
      );
      expect(state.highestUnlockedLevel, 2);
      expect(state.coins, 400);

      // Kar Topu 350 Altın ile açılır
      final boughtKartopu = await state.unlockCatWithCoins(getCatById('cat_kartopu'));
      expect(boughtKartopu, true);
      expect(state.isCatUnlocked(getCatById('cat_kartopu')), true);

      // Prenses Pati 12 Elmas ile açılır
      final boughtPrenses = await state.unlockCatWithGems(getCatById('cat_prenses'));
      expect(boughtPrenses, true);
      expect(state.isCatUnlocked(getCatById('cat_prenses')), true);
    });

    test('Mağaza ürün satın alma, kuşanma ve VIP tüm kilitleri açma', () async {
      final state = GameState();
      await state.completeLevel(
        levelNumber: 1,
        starsEarned: 3,
        coinsEarned: 500,
        gemsEarned: 0,
      );

      final goldBrush = kShopCatalog.firstWhere((i) => i.id == 'tool_brush_gold');
      final bought = await state.buyWithCurrency(goldBrush);
      expect(bought, true);
      expect(state.owns('tool_brush_gold'), true);
      expect(state.brushSpeedMultiplier, 2.0);

      final vipPack = kShopCatalog.firstWhere((i) => i.id == 'bundle_vip_all');
      final res = await StoreService.instance.purchaseRealMoneyItem(
        item: vipPack,
        gameState: state,
      );
      expect(res.success, true);
      expect(state.isVip, true);
      expect(state.isLevelUnlocked(10), true);
      expect(state.isCatUnlocked(getCatById('cat_kral')), true);
      expect(state.isFillingUnlocked(kFillingOptions.last), true);
      expect(state.isBracketUnlocked(kBracketOptions.last), true);
      expect(state.isCatUnlocked(getCatById('cat_unicat')), true);
      expect(state.isCatUnlocked(getCatById('cat_panda')), true);
      expect(state.isCatUnlocked(getCatById('cat_lion')), true);
      expect(state.isCatUnlocked(getCatById('cat_robot')), true);
    });

    test('Yeni 3D karakterler, tema kuşanma, aksesuar ve ücretsiz deneme bileti', () async {
      final state = GameState();
      expect(kCatPatients.length, 10);
      expect(state.freeTrialTickets, 2);
      expect(await state.useFreeTrialTicket(), true);
      expect(state.freeTrialTickets, 1);

      expect(state.equippedThemeId, 'theme_classic');
      final unicornTheme = kShopCatalog.firstWhere((i) => i.id == 'theme_unicorn');
      await state.deliverIapPurchase(unicornTheme);
      expect(state.owns('theme_unicorn'), true);
      expect(state.equippedThemeId, 'theme_unicorn');

      await state.equipAccessoryById('acc_doctor_hat');
      expect(state.equippedAccessoryId, 'acc_doctor_hat');
    });
  });
}
